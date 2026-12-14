use std::collections::HashMap;
use std::fs;
use std::path::Path;
use std::process::Command;
use std::time::UNIX_EPOCH;

pub fn sensors() {
    let mut found = Vec::new();
    let Ok(hwmons) = fs::read_dir("/sys/class/hwmon") else {
        return;
    };
    for hwmon in hwmons.flatten() {
        let dir = hwmon.path();
        let chip = fs::read_to_string(dir.join("name")).unwrap_or_default();
        let Ok(files) = fs::read_dir(&dir) else {
            continue;
        };
        for file in files.flatten() {
            let name = file.file_name().to_string_lossy().into_owned();
            let Some(base) = name
                .strip_prefix("temp")
                .and_then(|r| r.strip_suffix("_input"))
            else {
                continue;
            };
            let Some(milli) = fs::read_to_string(file.path())
                .ok()
                .and_then(|t| t.trim().parse::<i64>().ok())
            else {
                continue;
            };
            let label = fs::read_to_string(dir.join(format!("temp{base}_label")))
                .map(|l| l.trim().to_string())
                .unwrap_or_else(|_| format!("temp{base}"));
            found.push((format!("{} {label}", chip.trim()), milli / 1000));
        }
    }
    found.sort_by_key(|row| std::cmp::Reverse(row.1));
    for (label, degrees) in found.into_iter().take(6) {
        println!("{label}\t{degrees}");
    }
}

pub fn top(by: &str) {
    let Ok(out) = Command::new("ps")
        .args(["-eo", "comm=,%cpu=,rss="])
        .output()
    else {
        return;
    };
    let mut apps: HashMap<String, (f64, u64)> = HashMap::new();
    for line in String::from_utf8_lossy(&out.stdout).lines() {
        let parts: Vec<&str> = line.split_whitespace().collect();
        if parts.len() < 3 {
            continue;
        }
        let rss = parts[parts.len() - 1].parse().unwrap_or(0);
        let cpu = parts[parts.len() - 2].parse().unwrap_or(0.0);
        let name = parts[..parts.len() - 2].join(" ");
        let entry = apps.entry(name).or_default();
        entry.0 += cpu;
        entry.1 += rss;
    }
    let mut list: Vec<_> = apps.into_iter().collect();
    if by == "memory" {
        list.sort_by_key(|row| std::cmp::Reverse(row.1.1));
    } else {
        list.sort_by(|a, b| b.1.0.total_cmp(&a.1.0));
    }
    for (name, (cpu, rss)) in list.into_iter().take(6) {
        println!("{name}\t{cpu:.1}\t{rss}");
    }
}

pub fn recent(home: &Path) {
    let mut files = Vec::new();
    for dir in [
        "Downloads",
        "Documents",
        "Desktop",
        "Pictures/Screenshots",
        "Videos/Recordings",
    ] {
        let Ok(entries) = fs::read_dir(home.join(dir)) else {
            continue;
        };
        for entry in entries.flatten() {
            if entry.file_name().to_string_lossy().starts_with('.') {
                continue;
            }
            let Ok(meta) = entry.metadata() else {
                continue;
            };
            if !meta.is_file() {
                continue;
            }
            let time = meta
                .modified()
                .ok()
                .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
                .map_or(0.0, |d| d.as_secs_f64());
            files.push((time, entry.path()));
        }
    }
    files.sort_by(|a, b| b.0.total_cmp(&a.0));
    for (time, path) in files.into_iter().take(8) {
        println!("{time}\t{}", path.display());
    }
}
