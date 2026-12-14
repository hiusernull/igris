use std::fs;
use std::os::unix::fs::MetadataExt;
use std::path::{Path, PathBuf};
use std::process::Command;

use crate::json::quote;

fn size(path: &Path) -> u64 {
    let Ok(meta) = fs::symlink_metadata(path) else {
        return 0;
    };
    if meta.is_file() {
        return meta.blocks() * 512;
    }
    if !meta.is_dir() {
        return 0;
    }
    let mut total = 0;
    let mut stack = vec![path.to_path_buf()];
    while let Some(dir) = stack.pop() {
        let Ok(entries) = fs::read_dir(&dir) else {
            continue;
        };
        for entry in entries.flatten() {
            let Ok(kind) = entry.file_type() else {
                continue;
            };
            if kind.is_dir() {
                stack.push(entry.path());
            } else if kind.is_file() {
                total += entry.metadata().map_or(0, |m| m.blocks() * 512);
            }
        }
    }
    total
}

pub fn packages(text: &str) -> u64 {
    let mut lines = text.lines();
    while let Some(line) = lines.next() {
        if line == "%SIZE%" {
            return lines
                .next()
                .and_then(|v| v.trim().parse().ok())
                .unwrap_or(0);
        }
    }
    0
}

fn apps() -> u64 {
    let mut total = 0;
    if let Ok(entries) = fs::read_dir("/var/lib/pacman/local") {
        for entry in entries.flatten() {
            total += fs::read_to_string(entry.path().join("desc")).map_or(0, |t| packages(&t));
        }
    }
    total
}

fn disk() -> (u64, u64, u64) {
    let out = Command::new("df")
        .args(["-B1", "--output=size,used,avail", "/"])
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).into_owned())
        .unwrap_or_default();
    let nums: Vec<u64> = out
        .lines()
        .nth(1)
        .unwrap_or("")
        .split_whitespace()
        .filter_map(|n| n.parse().ok())
        .collect();
    match nums.as_slice() {
        [a, b, c] => (*a, *b, *c),
        _ => (0, 0, 0),
    }
}

fn home() -> Result<PathBuf, String> {
    std::env::var("HOME")
        .map(PathBuf::from)
        .map_err(|e| e.to_string())
}

fn report() -> Result<(), String> {
    let home = home()?;
    let (total, used, free) = disk();
    let mut parts = vec![("Apps & features".to_string(), apps())];
    for (name, dir) in [
        ("Documents", "Documents"),
        ("Pictures", "Pictures"),
        ("Videos", "Videos"),
        ("Music", "Music"),
        ("Downloads", "Downloads"),
        ("Desktop", "Desktop"),
        ("Temporary files", ".cache"),
        ("Recycle Bin", ".local/share/Trash"),
    ] {
        parts.push((name.to_string(), size(&home.join(dir))));
    }
    parts.push((
        "Package cache".to_string(),
        size(Path::new("/var/cache/pacman/pkg")),
    ));
    let known: u64 = parts.iter().map(|p| p.1).sum();
    parts.sort_by_key(|row| std::cmp::Reverse(row.1));
    parts.push(("Other".to_string(), used.saturating_sub(known)));
    let body: Vec<String> = parts
        .iter()
        .map(|(name, bytes)| format!("{{\"name\":{},\"bytes\":{bytes}}}", quote(name)))
        .collect();
    println!(
        "{{\"total\":{total},\"used\":{used},\"free\":{free},\"parts\":[{}]}}",
        body.join(",")
    );
    Ok(())
}

fn empty(dir: &Path) -> Result<(), String> {
    let Ok(entries) = fs::read_dir(dir) else {
        return Ok(());
    };
    for entry in entries.flatten() {
        let path = entry.path();
        let done = if entry.file_type().is_ok_and(|t| t.is_dir()) {
            fs::remove_dir_all(&path)
        } else {
            fs::remove_file(&path)
        };
        done.map_err(|e| format!("{}: {e}", path.display()))?;
    }
    Ok(())
}

pub fn run(args: &[String]) -> Result<(), String> {
    match (
        args.first().map(String::as_str),
        args.get(1).map(String::as_str),
    ) {
        (None, _) => report(),
        (Some("clean"), Some("temp")) => empty(&home()?.join(".cache/thumbnails")),
        (Some("clean"), Some("trash")) => {
            let trash = home()?.join(".local/share/Trash");
            empty(&trash.join("files"))?;
            empty(&trash.join("info"))
        }
        (Some("clean"), Some("packages")) => {
            let message = crate::launch::term(&["sudo".into(), "pacman".into(), "-Sc".into()]);
            if message.is_empty() {
                Ok(())
            } else {
                Err(message)
            }
        }
        _ => Err("usage: igris storage [clean temp|trash|packages]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_package_size() {
        assert_eq!(packages("%NAME%\nfoo\n\n%SIZE%\n12345\n\n"), 12345);
        assert_eq!(packages("%NAME%\nfoo\n"), 0);
    }

    #[test]
    fn sizes_a_tree() {
        let dir = std::env::temp_dir().join(format!("igris-size-{}", std::process::id()));
        fs::create_dir_all(dir.join("a")).unwrap();
        fs::write(dir.join("a/x"), [1u8; 10]).unwrap();
        fs::write(dir.join("y"), [1u8; 5]).unwrap();
        assert!(size(&dir) >= 15);
        empty(&dir).unwrap();
        assert_eq!(size(&dir), 0);
        fs::remove_dir(&dir).unwrap();
    }
}
