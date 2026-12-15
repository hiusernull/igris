use crate::{json, outputs, sway};
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

#[derive(Debug, PartialEq)]
enum Device {
    Backlight(String),
    Ddc(u32),
}

#[derive(Clone, Copy)]
struct Reading {
    current: u32,
    max: u32,
}

impl Reading {
    fn new(current: &str, max: &str) -> Option<Self> {
        let current = current.trim().parse().ok()?;
        let max = max.trim().parse().ok()?;
        (max > 0 && current <= max).then_some(Self { current, max })
    }

    fn percent(self) -> u32 {
        (100.0 * self.current as f64 / self.max as f64).round() as u32
    }

    fn units(self, percent: u32) -> u32 {
        (percent.clamp(1, 100) as f64 * self.max as f64 / 100.0)
            .round()
            .max(1.0) as u32
    }
}

fn ddc_reading(response: &str) -> Option<Reading> {
    response.lines().find_map(|line| {
        let parts = line.split_whitespace().collect::<Vec<_>>();
        match parts.as_slice() {
            ["VCP", "10", "C", current, max] => Reading::new(current, max),
            _ => None,
        }
    })
}

fn links(class: &Path, group: &str) -> Vec<(String, PathBuf)> {
    fs::read_dir(class.join(group))
        .into_iter()
        .flatten()
        .flatten()
        .filter_map(|entry| {
            Some((
                entry.file_name().into_string().ok()?,
                entry.path().canonicalize().ok()?,
            ))
        })
        .collect()
}

fn resolve(class: &Path, name: &str, internal: usize) -> Option<Device> {
    let connectors = links(class, "drm")
        .into_iter()
        .filter(|(id, path)| {
            id.split_once('-')
                .is_some_and(|(card, port)| port == name && card.starts_with("card"))
                && fs::read_to_string(path.join("status")).is_ok_and(|s| s.trim() == "connected")
        })
        .map(|(_, path)| path)
        .collect::<Vec<_>>();
    if connectors.len() != 1 {
        return None;
    }
    let connector = &connectors[0];
    let lights = links(class, "backlight");
    if let Some((id, _)) = lights.iter().find(|(_, path)| path.starts_with(connector)) {
        return Some(Device::Backlight(id.clone()));
    }
    if outputs::builtin(name) {
        if internal == 1
            && let [(id, path)] = lights.as_slice()
            && !id.starts_with("ddcci")
            && !path.components().any(|part| {
                part.as_os_str()
                    .to_str()
                    .is_some_and(|s| s.starts_with("card") && s.contains('-'))
            })
        {
            return Some(Device::Backlight(id.clone()));
        }
        return None;
    }
    let bus = connector.join("ddc").canonicalize().ok()?;
    Some(Device::Ddc(
        bus.file_name()?
            .to_str()?
            .strip_prefix("i2c-")?
            .parse()
            .ok()?,
    ))
}

fn command(program: &str, args: &[&str]) -> Option<String> {
    let output = Command::new("timeout")
        .args(["-k", "1", "4", program])
        .args(args)
        .env("LC_ALL", "C")
        .output()
        .ok()?;
    output
        .status
        .success()
        .then(|| String::from_utf8_lossy(&output.stdout).into_owned())
}

impl Device {
    fn kind(&self) -> &'static str {
        match self {
            Self::Backlight(_) => "backlight",
            Self::Ddc(_) => "ddc",
        }
    }

    fn read(&self) -> Option<Reading> {
        match self {
            Self::Backlight(id) => {
                let dir = Path::new("/sys/class/backlight").join(id);
                Reading::new(
                    &fs::read_to_string(dir.join("brightness")).ok()?,
                    &fs::read_to_string(dir.join("max_brightness")).ok()?,
                )
            }
            Self::Ddc(bus) => {
                if !Path::new(&format!("/dev/i2c-{bus}")).exists() {
                    return None;
                }
                ddc_reading(&command(
                    "ddcutil",
                    &["--bus", &bus.to_string(), "--terse", "getvcp", "10"],
                )?)
            }
        }
    }

    fn write(&self, units: u32) -> Option<Reading> {
        match self {
            Self::Backlight(id) => command(
                "brightnessctl",
                &["-c", "backlight", "-d", id, "set", &units.to_string()],
            )?,
            Self::Ddc(bus) => command(
                "ddcutil",
                &[
                    "--bus",
                    &bus.to_string(),
                    "setvcp",
                    "10",
                    &units.to_string(),
                ],
            )?,
        };
        self.read()
    }
}

fn report(name: &str, kind: &str, level: u32) -> String {
    format!(
        r#"{{"name":{},"kind":"{kind}","level":{level}}}"#,
        json::quote(name)
    )
}

pub fn run(args: &[String]) -> Result<(), String> {
    let Some(json::Value::Arr(outputs)) = json::parse(&sway::outputs()?) else {
        return Err("cannot read Sway outputs".into());
    };
    let internal = outputs
        .iter()
        .filter(|o| outputs::builtin(o.str("name")))
        .count();
    let active = outputs
        .iter()
        .filter(|o| o.flag("active"))
        .collect::<Vec<_>>();
    let target = match args {
        [] => None,
        [list] if list == "list" => None,
        [key] if matches!(key.as_str(), "up" | "down") => {
            let screen = active
                .iter()
                .find(|o| o.flag("focused"))
                .or_else(|| (active.len() == 1).then(|| &active[0]))
                .ok_or("no focused display")?;
            Some(screen.str("name"))
        }
        [set, name, _] if set == "set" => Some(name.as_str()),
        _ => return Err("usage: igris brightness [list|up|down|set OUTPUT 1..100]".into()),
    };
    let mut results = Vec::new();
    for output in active {
        let name = output.str("name");
        if target.is_some_and(|t| t != name) {
            continue;
        }
        let hardware = resolve(Path::new("/sys/class"), name, internal)
            .and_then(|device| device.read().map(|reading| (device, reading)));
        let Some((device, mut reading)) = hardware else {
            if target.is_some() {
                return Err(format!("{name}: no readable backlight or DDC/CI control"));
            }
            results.push(report(name, "software", 100));
            continue;
        };
        if target.is_some() {
            let percent = match args[0].as_str() {
                "up" => (reading.percent() + 5).min(100),
                "down" => reading.percent().saturating_sub(5).max(1),
                _ => args[2]
                    .parse::<u32>()
                    .ok()
                    .filter(|p| (1..=100).contains(p))
                    .ok_or("brightness must be 1..100")?,
            };
            reading = device
                .write(reading.units(percent))
                .ok_or_else(|| format!("{name}: failed to update or verify brightness"))?;
        }
        results.push(report(name, device.kind(), reading.percent()));
    }
    if target.is_some() && results.is_empty() {
        return Err("display is disconnected or disabled".into());
    }
    println!("[{}]", results.join(","));
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::os::unix::fs::symlink;

    #[test]
    fn ddc_accepts_only_a_valid_continuous_luminance_reading() {
        let r = ddc_reading("notice\nVCP 10 C 51 255\n").unwrap();
        assert_eq!(r.percent(), 20);
        assert_eq!(r.units(20), 51);
        for line in [
            "VCP 10 ERR",
            "VCP 10 NC 40 80",
            "VCP 12 C 10 100",
            "VCP 10 C 0 0",
            "VCP 10 C 50 25",
            "VCP 10 C -1 100",
        ] {
            assert!(ddc_reading(line).is_none());
        }
    }

    #[test]
    fn brightness_scales_to_the_native_range_without_blacking_out() {
        let r = Reading::new("32768\n", "65535\n").unwrap();
        assert_eq!(r.percent(), 50);
        assert_eq!(r.units(50), 32768);
        assert_eq!(r.units(0), 655);
        assert_eq!(r.units(105), 65535);
        assert_eq!(Reading::new("4", "8").unwrap().units(1), 1);
    }

    #[test]
    fn maps_device_paths_without_assuming_display_order() {
        let root = std::env::temp_dir().join(format!("igris-brightness-{}", std::process::id()));
        fs::create_dir(&root).unwrap();
        let drm = root.join("drm");
        let lights = root.join("backlight");
        let edp = drm.join("card1-eDP-1");
        let hdmi = drm.join("card1-HDMI-A-1");
        let dp = drm.join("card1-DP-2");
        fs::create_dir_all(&lights).unwrap();
        for connector in [&edp, &hdmi, &dp] {
            fs::create_dir_all(connector).unwrap();
            fs::write(connector.join("status"), "connected\n").unwrap();
        }
        fs::create_dir(edp.join("amdgpu_bl1")).unwrap();
        symlink(edp.join("amdgpu_bl1"), lights.join("amdgpu_bl1")).unwrap();
        for (connector, bus) in [(&hdmi, "i2c-3"), (&dp, "i2c-17")] {
            fs::create_dir(root.join(bus)).unwrap();
            symlink(root.join(bus), connector.join("ddc")).unwrap();
        }
        assert_eq!(resolve(&root, "HDMI-A-1", 1), Some(Device::Ddc(3)));
        assert_eq!(resolve(&root, "DP-2", 1), Some(Device::Ddc(17)));
        assert_eq!(
            resolve(&root, "eDP-1", 1),
            Some(Device::Backlight("amdgpu_bl1".into()))
        );
        assert_eq!(resolve(&root, "HEADLESS-1", 1), None);
        fs::write(hdmi.join("status"), "disconnected").unwrap();
        assert_eq!(resolve(&root, "HDMI-A-1", 1), None);
        fs::create_dir(drm.join("card0-DP-2")).unwrap();
        fs::write(drm.join("card0-DP-2/status"), "connected").unwrap();
        assert_eq!(resolve(&root, "DP-2", 1), None);
        fs::remove_dir_all(root).unwrap();
    }
}
