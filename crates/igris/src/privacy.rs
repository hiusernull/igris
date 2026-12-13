use crate::json::{self, Value, quote};
use std::collections::BTreeSet;
use std::fs;
use std::process::Command;

pub fn recorders(dump: &Value) -> BTreeSet<String> {
    let Value::Arr(list) = dump else {
        return BTreeSet::new();
    };
    list.iter()
        .filter_map(|o| o.get("info")?.get("props"))
        .filter(|p| p.str("media.class") == "Stream/Input/Audio")
        .map(|p| {
            let name = p.str("application.name");
            let name = name.strip_suffix(" input").unwrap_or(name);
            if name.is_empty() {
                p.str("application.process.binary").to_string()
            } else {
                name.to_string()
            }
        })
        .filter(|n| !n.is_empty())
        .collect()
}

fn name(pid: &str) -> String {
    fs::read_to_string(format!("/proc/{pid}/comm"))
        .map(|s| s.trim().to_string())
        .unwrap_or_default()
}

fn cameras() -> BTreeSet<String> {
    let mut out = BTreeSet::new();
    let Ok(procs) = fs::read_dir("/proc") else {
        return out;
    };
    for entry in procs.flatten() {
        let pid = entry.file_name().to_string_lossy().to_string();
        if !pid.chars().all(|c| c.is_ascii_digit()) {
            continue;
        }
        let Ok(fds) = fs::read_dir(entry.path().join("fd")) else {
            continue;
        };
        if fds
            .flatten()
            .filter_map(|fd| fs::read_link(fd.path()).ok())
            .any(|t| t.to_string_lossy().starts_with("/dev/video"))
        {
            let n = name(&pid);
            if !n.is_empty() {
                out.insert(n);
            }
        }
    }
    out
}

fn list(set: &BTreeSet<String>) -> String {
    let items: Vec<String> = set.iter().map(|s| quote(s)).collect();
    format!("[{}]", items.join(","))
}

pub fn run() -> Result<(), String> {
    let dump = Command::new("pw-dump")
        .output()
        .ok()
        .and_then(|o| json::parse(&String::from_utf8_lossy(&o.stdout)))
        .unwrap_or(Value::Arr(Vec::new()));
    println!(
        "{{\"camera\":{},\"microphone\":{}}}",
        list(&cameras()),
        list(&recorders(&dump))
    );
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_apps_that_record_audio() {
        let dump = json::parse(
            r#"[{"info":{"props":{"media.class":"Stream/Output/Audio","application.name":"Brave"}}},
                {"info":{"props":{"media.class":"Stream/Input/Audio","application.name":"Brave input"}}},
                {"info":{"props":{"media.class":"Stream/Input/Audio","application.process.binary":"arecord"}}},
                {"info":null}]"#,
        )
        .unwrap();
        let found: Vec<String> = recorders(&dump).into_iter().collect();
        assert_eq!(found, ["Brave", "arecord"]);
    }
}
