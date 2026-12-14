use crate::json::{self, Value};
use crate::paths::Paths;
use crate::sway;
use std::fs;

#[derive(Debug, Clone, PartialEq)]
pub struct Mouse {
    pub left: bool,
    pub speed: f64,
    pub scroll: f64,
    pub pad: bool,
    pub tap: bool,
    pub natural: bool,
    pub padspeed: f64,
    pub dwt: bool,
}

impl Default for Mouse {
    fn default() -> Self {
        Self {
            left: false,
            speed: 0.0,
            scroll: 1.0,
            pad: true,
            tap: true,
            natural: true,
            padspeed: 0.0,
            dwt: true,
        }
    }
}

fn on(flag: bool) -> &'static str {
    if flag { "enabled" } else { "disabled" }
}

impl Mouse {
    fn read(value: &Value) -> Self {
        let base = Self::default();
        let flag = |key: &str, fallback: bool| match value.get(key) {
            Some(Value::Bool(b)) => *b,
            _ => fallback,
        };
        let num = |key: &str, fallback: f64| match value.get(key) {
            Some(Value::Num(n)) => *n,
            _ => fallback,
        };
        Self {
            left: flag("left", base.left),
            speed: num("speed", base.speed),
            scroll: num("scroll", base.scroll),
            pad: flag("pad", base.pad),
            tap: flag("tap", base.tap),
            natural: flag("natural", base.natural),
            padspeed: num("padspeed", base.padspeed),
            dwt: flag("dwt", base.dwt),
        }
    }

    fn json(&self) -> String {
        format!(
            "{{\"left\":{},\"speed\":{},\"scroll\":{},\"pad\":{},\"tap\":{},\"natural\":{},\"padspeed\":{},\"dwt\":{}}}",
            self.left,
            self.speed,
            self.scroll,
            self.pad,
            self.tap,
            self.natural,
            self.padspeed,
            self.dwt
        )
    }

    pub fn lines(&self) -> Vec<String> {
        vec![
            format!("input type:pointer left_handed {}", on(self.left)),
            format!("input type:pointer pointer_accel {:.2}", self.speed),
            format!("input type:pointer scroll_factor {:.2}", self.scroll),
            format!("input type:touchpad left_handed {}", on(self.left)),
            format!("input type:touchpad scroll_factor {:.2}", self.scroll),
            format!("input type:touchpad events {}", on(self.pad)),
            format!("input type:touchpad tap {}", on(self.tap)),
            format!("input type:touchpad natural_scroll {}", on(self.natural)),
            format!("input type:touchpad pointer_accel {:.2}", self.padspeed),
            format!("input type:touchpad dwt {}", on(self.dwt)),
        ]
    }

    fn set(&mut self, key: &str, value: &str) -> Result<(), String> {
        let flag = || match value {
            "on" | "true" => Ok(true),
            "off" | "false" => Ok(false),
            _ => Err(format!("{key} takes on or off")),
        };
        let num = |low: f64, high: f64| {
            value
                .parse::<f64>()
                .ok()
                .filter(|n| (low..=high).contains(n))
                .ok_or_else(|| format!("{key} must be between {low} and {high}"))
        };
        match key {
            "left" => self.left = flag()?,
            "speed" => self.speed = num(-1.0, 1.0)?,
            "scroll" => self.scroll = num(0.25, 4.0)?,
            "pad" => self.pad = flag()?,
            "tap" => self.tap = flag()?,
            "natural" => self.natural = flag()?,
            "padspeed" => self.padspeed = num(-1.0, 1.0)?,
            "dwt" => self.dwt = flag()?,
            _ => return Err(format!("unknown mouse setting: {key}")),
        }
        Ok(())
    }
}

fn load(paths: &Paths) -> Mouse {
    fs::read_to_string(paths.state.join("mouse.json"))
        .ok()
        .and_then(|t| json::parse(&t))
        .map(|v| Mouse::read(&v))
        .unwrap_or_default()
}

pub fn ensure(paths: &Paths) {
    let file = paths.state.join("mouse");
    if !file.exists() {
        let _ = fs::write(file, "");
    }
}

pub fn run(paths: &Paths, args: &[String]) -> Result<(), String> {
    let mut mouse = load(paths);
    match (args.first().map(String::as_str), args.get(1), args.get(2)) {
        (None, _, _) => {
            let pad = sway::inputs().is_ok_and(|t| {
                t.contains("\"type\": \"touchpad\"") || t.contains("\"type\":\"touchpad\"")
            });
            let json = mouse.json();
            println!("{},\"touchpad\":{pad}}}", &json[..json.len() - 1]);
            Ok(())
        }
        (Some("set"), Some(key), Some(value)) => {
            mouse.set(key, value)?;
            fs::create_dir_all(&paths.state).map_err(|e| e.to_string())?;
            fs::write(paths.state.join("mouse.json"), mouse.json() + "\n")
                .map_err(|e| e.to_string())?;
            let lines = mouse.lines();
            fs::write(paths.state.join("mouse"), lines.join("\n") + "\n")
                .map_err(|e| e.to_string())?;
            sway::run(&lines.join("; ")).map(|_| ())
        }
        _ => Err("usage: igris mouse [set <key> <value>]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn round_trips_settings() {
        let mut m = Mouse::default();
        m.set("left", "on").unwrap();
        m.set("speed", "-0.5").unwrap();
        assert_eq!(Mouse::read(&json::parse(&m.json()).unwrap()), m);
        assert!(m.set("speed", "3").is_err());
        assert!(m.set("tap", "maybe").is_err());
    }

    #[test]
    fn writes_sway_lines() {
        let lines = Mouse::default().lines();
        assert!(lines.contains(&"input type:touchpad tap enabled".to_string()));
        assert!(lines.contains(&"input type:pointer pointer_accel 0.00".to_string()));
    }
}
