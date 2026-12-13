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

pub fn run(paths: &Paths, args: &[String]) -> Result<(), String> {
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
        _ => Err("usage: igris outputs save".into()),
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
}
