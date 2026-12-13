use crate::json::quote;
use std::collections::BTreeMap;
use std::fs;
use std::path::{Path, PathBuf};

#[derive(Debug, Default, PartialEq)]
pub struct Entry {
    pub name: String,
    pub icon: String,
    pub hidden: bool,
    pub only: Vec<String>,
    pub not: Vec<String>,
}

pub fn parse(text: &str) -> Entry {
    let mut entry = Entry::default();
    let mut section = false;
    let list = |v: &str| -> Vec<String> {
        v.split(';')
            .filter(|s| !s.is_empty())
            .map(|s| s.to_lowercase())
            .collect()
    };
    for line in text.lines() {
        let line = line.trim();
        if line.starts_with('[') {
            section = line == "[Desktop Entry]";
            continue;
        }
        let Some((key, value)) = line.split_once('=') else {
            continue;
        };
        if !section {
            continue;
        }
        match key.trim() {
            "Name" => entry.name = value.trim().to_string(),
            "Icon" => entry.icon = value.trim().to_string(),
            "Hidden" => entry.hidden |= value.trim() == "true",
            "X-GNOME-Autostart-enabled" => entry.hidden |= value.trim() == "false",
            "OnlyShowIn" => entry.only = list(value),
            "NotShowIn" => entry.not = list(value),
            _ => {}
        }
    }
    entry
}

fn shown(entry: &Entry) -> bool {
    (entry.only.is_empty() || entry.only.iter().any(|d| d == "sway"))
        && !entry.not.iter().any(|d| d == "sway")
}

fn user(config: &Path) -> PathBuf {
    config.join("autostart")
}

fn files(config: &Path) -> BTreeMap<String, PathBuf> {
    let mut map = BTreeMap::new();
    for dir in [PathBuf::from("/etc/xdg/autostart"), user(config)] {
        let Ok(list) = fs::read_dir(&dir) else {
            continue;
        };
        for item in list.flatten() {
            let name = item.file_name().to_string_lossy().to_string();
            if name.ends_with(".desktop") {
                map.insert(name, item.path());
            }
        }
    }
    map
}

pub fn run(config: &Path, args: &[String]) -> Result<(), String> {
    match (args.first().map(String::as_str), args.get(1), args.get(2)) {
        (Some("list") | None, _, _) => {
            let rows: Vec<String> = files(config)
                .iter()
                .filter_map(|(id, path)| {
                    let entry = parse(&fs::read_to_string(path).ok()?);
                    shown(&entry).then(|| {
                        format!(
                            "{{\"id\":{},\"name\":{},\"icon\":{},\"enabled\":{}}}",
                            quote(id),
                            quote(if entry.name.is_empty() {
                                id
                            } else {
                                &entry.name
                            }),
                            quote(&entry.icon),
                            !entry.hidden
                        )
                    })
                })
                .collect();
            println!("[{}]", rows.join(","));
            Ok(())
        }
        (Some("set"), Some(id), Some(state)) => {
            let source = files(config)
                .remove(id)
                .ok_or(format!("no startup entry {id}"))?;
            let text = fs::read_to_string(&source).map_err(|e| e.to_string())?;
            let kept: Vec<&str> = text
                .lines()
                .filter(|l| {
                    !l.starts_with("Hidden=") && !l.starts_with("X-GNOME-Autostart-enabled=")
                })
                .collect();
            let mut out = Vec::new();
            for line in kept {
                out.push(line.to_string());
                if line.trim() == "[Desktop Entry]" {
                    out.push(format!("Hidden={}", state != "on"));
                }
            }
            let dir = user(config);
            fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
            fs::write(dir.join(id), out.join("\n") + "\n").map_err(|e| e.to_string())
        }
        _ => Err("usage: igris startup [list | set <id.desktop> on|off]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_autostart_entries() {
        let entry = parse(
            "[Desktop Entry]\nName=Applet\nIcon=nm\nOnlyShowIn=GNOME;sway;\nX-GNOME-Autostart-enabled=false\n[Action x]\nName=Other\n",
        );
        assert_eq!(entry.name, "Applet");
        assert!(entry.hidden);
        assert!(shown(&entry));
        assert!(!shown(&parse("[Desktop Entry]\nNotShowIn=sway;\n")));
    }
}
