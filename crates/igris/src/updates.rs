use crate::json::quote;
use crate::launch;
use crate::paths::Paths;
use std::fs;
use std::os::unix::fs::symlink;
use std::process::Command;
use std::time::{SystemTime, UNIX_EPOCH};

pub fn parse(text: &str) -> Vec<(String, String, String)> {
    text.lines()
        .filter_map(|l| {
            let mut parts = l.split_whitespace();
            let name = parts.next()?;
            let from = parts.next()?;
            let _arrow = parts.next()?;
            let to = parts.next()?;
            Some((name.to_string(), from.to_string(), to.to_string()))
        })
        .collect()
}

fn check(paths: &Paths) -> Result<String, String> {
    let home = std::env::var("HOME").map_err(|_| "HOME is not set")?;
    let cache = std::env::var("XDG_CACHE_HOME").unwrap_or(format!("{home}/.cache"));
    let db = std::path::Path::new(&cache).join("igris/pacman");
    fs::create_dir_all(&db).map_err(|e| e.to_string())?;
    let local = db.join("local");
    if !local.exists() {
        symlink("/var/lib/pacman/local", &local).map_err(|e| e.to_string())?;
    }
    let synced = Command::new("fakeroot")
        .args(["--", "pacman", "-Sy", "--dbpath"])
        .arg(&db)
        .args(["--logfile", "/dev/null", "--disable-sandbox"])
        .output()
        .map_err(|e| format!("pacman: {e}"))?;
    if !synced.status.success() {
        return Err(String::from_utf8_lossy(&synced.stderr).trim().to_string());
    }
    let out = Command::new("pacman")
        .args(["-Qu", "--dbpath"])
        .arg(&db)
        .output()
        .map_err(|e| format!("pacman: {e}"))?;
    let rows: Vec<String> = parse(&String::from_utf8_lossy(&out.stdout))
        .iter()
        .map(|(n, f, t)| {
            format!(
                "{{\"name\":{},\"from\":{},\"to\":{}}}",
                quote(n),
                quote(f),
                quote(t)
            )
        })
        .collect();
    let now = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map_or(0, |d| d.as_secs());
    let json = format!("{{\"checked\":{now},\"list\":[{}]}}", rows.join(","));
    let _ = fs::create_dir_all(&paths.state);
    fs::write(paths.state.join("updates.json"), &json).map_err(|e| e.to_string())?;
    Ok(json)
}

pub fn run(paths: &Paths, args: &[String]) -> Result<(), String> {
    match args.first().map(String::as_str) {
        None => {
            let saved = fs::read_to_string(paths.state.join("updates.json"))
                .unwrap_or("{\"checked\":0,\"list\":[]}".into());
            println!("{}", saved.trim());
            Ok(())
        }
        Some("check") => {
            println!("{}", check(paths)?);
            Ok(())
        }
        Some("install") => {
            let error = launch::term(&["sudo".into(), "pacman".into(), "-Syu".into()]);
            if error.is_empty() { Ok(()) } else { Err(error) }
        }
        _ => Err("usage: igris updates [check | install]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_pacman_update_lines() {
        let list = parse("linux 6.1-1 -> 6.2-1\nmesa 1:24-1 -> 1:25-1 [ignored]\n");
        assert_eq!(list.len(), 2);
        assert_eq!(list[0], ("linux".into(), "6.1-1".into(), "6.2-1".into()));
    }
}
