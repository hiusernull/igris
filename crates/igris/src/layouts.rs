use crate::json::{self, Value, quote};
use crate::paths::Paths;
use crate::sway;
use std::fs;

pub fn catalog(text: &str) -> Vec<(String, String)> {
    let mut inside = false;
    let mut out = Vec::new();
    for line in text.lines() {
        if line.starts_with('!') {
            inside = line.trim() == "! layout";
            continue;
        }
        if !inside {
            continue;
        }
        let line = line.trim();
        if let Some((code, name)) = line.split_once(char::is_whitespace) {
            out.push((code.to_string(), name.trim().to_string()));
        }
    }
    out
}

fn current(list: &[(String, String)]) -> String {
    let Some(Value::Arr(inputs)) = sway::inputs().ok().and_then(|t| json::parse(&t)) else {
        return String::new();
    };
    let Some(board) = inputs.iter().find(|i| i.str("type") == "keyboard") else {
        return String::new();
    };
    board
        .list("xkb_layout_names")
        .iter()
        .filter_map(|n| match n {
            Value::Str(name) => list.iter().find(|(_, d)| d == name).map(|(c, _)| c.clone()),
            _ => None,
        })
        .collect::<Vec<_>>()
        .join(",")
}

fn line(codes: &str) -> String {
    format!("input type:keyboard xkb_layout {codes}")
}

pub fn ensure(paths: &Paths) {
    let file = paths.state.join("input");
    if !file.exists() {
        let _ = fs::write(file, "");
    }
}

pub fn run(paths: &Paths, args: &[String]) -> Result<(), String> {
    let file = paths.state.join("input");
    match (args.first().map(String::as_str), args.get(1)) {
        (None, _) => {
            let saved = fs::read_to_string(&file).unwrap_or_default();
            let base = fs::read_to_string("/usr/share/X11/xkb/rules/base.lst").unwrap_or_default();
            let list = catalog(&base);
            let mut active = saved
                .split_whitespace()
                .last()
                .filter(|_| !saved.trim().is_empty())
                .unwrap_or("")
                .to_string();
            if active.is_empty() {
                active = current(&list);
            }
            let all: Vec<String> = list
                .iter()
                .map(|(c, n)| format!("[{},{}]", quote(c), quote(n)))
                .collect();
            println!(
                "{{\"active\":{},\"all\":[{}]}}",
                quote(&active),
                all.join(",")
            );
            Ok(())
        }
        (Some("set"), Some(codes)) => {
            if codes.is_empty()
                || !codes
                    .chars()
                    .all(|c| c.is_ascii_alphanumeric() || c == ',' || c == '_' || c == '-')
            {
                return Err("layouts must look like tr,us".into());
            }
            let _ = fs::create_dir_all(&paths.state);
            fs::write(&file, line(codes) + "\n").map_err(|e| e.to_string())?;
            sway::run(&line(codes)).map(|_| ())
        }
        _ => Err("usage: igris layouts [set <codes>]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_the_layout_section() {
        let text = "! model\n  pc105 Generic\n\n! layout\n  tr              Turkish\n  us              English (US)\n\n! variant\n  f tr: Turkish (F)\n";
        let list = catalog(text);
        assert_eq!(list.len(), 2);
        assert_eq!(list[1], ("us".to_string(), "English (US)".to_string()));
    }
}
