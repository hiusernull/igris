use crate::json::{self, Value};
use crate::paths::Paths;
use crate::sway;
use std::fs;

pub fn line(output: &Value) -> String {
    let name = output.str("name");
    if !output.flag("active") {
        return format!("output {name} disable");
    }
    let mut parts = vec![format!("output {name}")];
    if let Some(mode) = output.get("current_mode") {
        let refresh = mode.num("refresh");
        let size = format!("{}x{}", mode.num("width") as i64, mode.num("height") as i64);
        if refresh > 0.0 {
            parts.push(format!("mode {size}@{:.3}Hz", refresh / 1000.0));
        } else {
            parts.push(format!("mode {size}"));
        }
    }
    if let Some(rect) = output.get("rect") {
        parts.push(format!(
            "position {} {}",
            rect.num("x") as i64,
            rect.num("y") as i64
        ));
    }
    let scale = output.num("scale");
    if scale > 0.0 {
        parts.push(format!("scale {scale}"));
    }
    let transform = output.str("transform");
    if !transform.is_empty() {
        parts.push(format!("transform {transform}"));
    }
    parts.join(" ")
}

pub struct Screen {
    pub name: String,
    pub width: i64,
}

pub(crate) fn builtin(name: &str) -> bool {
    ["eDP", "LVDS", "DSI"].iter().any(|p| name.starts_with(p))
}

pub fn plan(mode: &str, screens: &[Screen]) -> Result<Vec<String>, String> {
    if screens.len() < 2 {
        return Err("only one display is connected".into());
    }
    let main = screens
        .iter()
        .position(|s| builtin(&s.name))
        .or_else(|| (0..screens.len()).min_by(|a, b| screens[*a].name.cmp(&screens[*b].name)))
        .unwrap_or(0);
    let first = &screens[main];
    let others: Vec<&Screen> = screens
        .iter()
        .enumerate()
        .filter(|(i, _)| *i != main)
        .map(|(_, s)| s)
        .collect();
    let mut out = Vec::new();
    match mode {
        "pc" => {
            out.push(format!("output {} enable position 0 0", first.name));
            out.extend(others.iter().map(|s| format!("output {} disable", s.name)));
        }
        "second" => {
            let mut x = 0;
            for s in &others {
                out.push(format!("output {} enable position {x} 0", s.name));
                x += s.width.max(1);
            }
            out.push(format!("output {} disable", first.name));
        }
        "extend" => {
            out.push(format!("output {} enable position 0 0", first.name));
            let mut x = first.width.max(1);
            for s in &others {
                out.push(format!("output {} enable position {x} 0", s.name));
                x += s.width.max(1);
            }
        }
        _ => return Err("usage: igris outputs project pc|extend|second".into()),
    }
    Ok(out)
}

fn screens() -> Result<Vec<Screen>, String> {
    let Some(Value::Arr(list)) = json::parse(&sway::outputs()?) else {
        return Err("sway: unreadable outputs".into());
    };
    Ok(list
        .iter()
        .map(|o| {
            let width = o
                .get("rect")
                .map(|r| r.num("width") as i64)
                .filter(|w| *w > 0)
                .or_else(|| {
                    o.list("modes")
                        .first()
                        .map(|m| (m.num("width") / o.num("scale").max(1.0)) as i64)
                })
                .unwrap_or(1920);
            Screen {
                name: o.str("name").to_string(),
                width,
            }
        })
        .collect())
}

pub fn run(paths: &Paths, args: &[String]) -> Result<(), String> {
    if args.first().map(String::as_str) == Some("project") {
        let mode = args.get(1).map(String::as_str).unwrap_or("");
        for command in plan(mode, &screens()?)? {
            sway::run(&command)?;
        }
        return run(paths, &["save".to_string()]);
    }
    match args.first().map(String::as_str) {
        Some("save") => {
            let list = json::parse(&sway::outputs()?).ok_or("sway: unreadable outputs")?;
            let Value::Arr(list) = list else {
                return Err("sway: unreadable outputs".into());
            };
            let text: Vec<String> = list.iter().map(line).collect();
            let file = paths.state.join("outputs");
            let _ = fs::create_dir_all(&paths.state);
            fs::write(&file, text.join("\n") + "\n")
                .map_err(|e| format!("cannot write {}: {e}", file.display()))
        }
        _ => Err("usage: igris outputs save | project pc|extend|second".into()),
    }
}

pub fn ensure(paths: &Paths) {
    let file = paths.state.join("outputs");
    if !file.exists() {
        let _ = fs::write(file, "");
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn writes_a_sway_output_line() {
        let output = json::parse(
            r#"{"name":"DP-1","active":true,"scale":1.25,"transform":"normal","rect":{"x":0,"y":0},"current_mode":{"width":2560,"height":1440,"refresh":143998}}"#,
        )
        .unwrap();
        assert_eq!(
            line(&output),
            "output DP-1 mode 2560x1440@143.998Hz position 0 0 scale 1.25 transform normal"
        );
        let off = json::parse(r#"{"name":"HDMI-A-1","active":false}"#).unwrap();
        assert_eq!(line(&off), "output HDMI-A-1 disable");
    }

    #[test]
    fn plans_projection_modes() {
        let screens = [
            Screen {
                name: "HDMI-A-1".into(),
                width: 1920,
            },
            Screen {
                name: "eDP-1".into(),
                width: 1536,
            },
        ];
        assert_eq!(
            plan("pc", &screens).unwrap(),
            [
                "output eDP-1 enable position 0 0",
                "output HDMI-A-1 disable"
            ]
        );
        assert_eq!(
            plan("extend", &screens).unwrap(),
            [
                "output eDP-1 enable position 0 0",
                "output HDMI-A-1 enable position 1536 0"
            ]
        );
        assert_eq!(
            plan("second", &screens).unwrap(),
            [
                "output HDMI-A-1 enable position 0 0",
                "output eDP-1 disable"
            ]
        );
        assert!(plan("pc", &screens[..1]).is_err());
        let plain = [
            Screen {
                name: "HDMI-A-2".into(),
                width: 1920,
            },
            Screen {
                name: "DP-1".into(),
                width: 2560,
            },
        ];
        assert_eq!(
            plan("pc", &plain).unwrap()[0],
            "output DP-1 enable position 0 0"
        );
    }
}
