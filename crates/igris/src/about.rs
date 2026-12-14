use crate::json::quote;
use std::fs;
use std::process::Command;

fn read(path: &str) -> String {
    fs::read_to_string(path)
        .unwrap_or_default()
        .trim()
        .to_string()
}

pub fn field<'a>(text: &'a str, key: &str) -> Option<&'a str> {
    text.lines().find_map(|l| {
        let (k, v) = l.split_once(['=', ':'])?;
        (k.trim() == key).then(|| v.trim().trim_matches('"'))
    })
}

pub fn first_date(log: &str) -> Option<&str> {
    let line = log.lines().next()?;
    let inside = line.strip_prefix('[')?.split(']').next()?;
    inside.get(..10)
}

pub fn run() -> Result<(), String> {
    let cpuinfo = read("/proc/cpuinfo");
    let meminfo = read("/proc/meminfo");
    let release = read("/etc/os-release");
    let memory = field(&meminfo, "MemTotal")
        .and_then(|v| v.split_whitespace().next()?.parse::<u64>().ok())
        .unwrap_or(0)
        * 1024;
    let threads = cpuinfo
        .lines()
        .filter(|l| l.starts_with("processor"))
        .count();
    let vendor = read("/sys/class/dmi/id/sys_vendor");
    let family = read("/sys/class/dmi/id/product_family");
    let product = if family.contains(' ') {
        family
    } else {
        read("/sys/class/dmi/id/product_name")
    };
    let model = format!("{vendor} {product}").trim().to_string();
    let log = fs::read_to_string("/var/log/pacman.log").unwrap_or_default();
    let sway = Command::new("swaymsg")
        .args(["-t", "get_version", "-r"])
        .output()
        .ok()
        .and_then(|o| crate::json::parse(&String::from_utf8_lossy(&o.stdout)))
        .map(|v| {
            let original = v.str("sway_original_version");
            if original.is_empty() {
                format!("sway {}", v.str("human_readable"))
            } else {
                format!("SwayFX {} (sway {original})", v.str("human_readable"))
            }
        })
        .unwrap_or_default();
    let rows = [
        ("name", read("/proc/sys/kernel/hostname")),
        ("model", model),
        (
            "processor",
            field(&cpuinfo, "model name").unwrap_or("").to_string(),
        ),
        ("threads", threads.to_string()),
        ("memory", memory.to_string()),
        (
            "type",
            format!(
                "64-bit operating system, {} processor",
                std::env::consts::ARCH
            ),
        ),
        (
            "os",
            field(&release, "PRETTY_NAME")
                .unwrap_or("Linux")
                .to_string(),
        ),
        ("kernel", read("/proc/sys/kernel/osrelease")),
        ("installed", first_date(&log).unwrap_or("").to_string()),
        ("sway", sway),
    ];
    let body: Vec<String> = rows
        .iter()
        .map(|(k, v)| format!("{}:{}", quote(k), quote(v)))
        .collect();
    println!("{{{}}}", body.join(","));
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_fields_and_dates() {
        assert_eq!(
            field("model name\t: AMD Ryzen 5\n", "model name"),
            Some("AMD Ryzen 5")
        );
        assert_eq!(
            field("PRETTY_NAME=\"Arch Linux\"\n", "PRETTY_NAME"),
            Some("Arch Linux")
        );
        assert_eq!(
            first_date("[2025-03-01T10:00:00+0300] [PACMAN] Running\n"),
            Some("2025-03-01")
        );
    }
}
