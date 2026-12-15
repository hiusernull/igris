use std::fs;
use std::os::unix::process::CommandExt;
use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};
use std::thread;
use std::time::Duration;
use std::time::{SystemTime, UNIX_EPOCH};

fn running() -> Vec<String> {
    let Ok(display) = std::env::var("WAYLAND_DISPLAY") else {
        return Vec::new();
    };
    let tag = format!("IGRIS_WALLPAPER={display}");
    let Ok(entries) = fs::read_dir("/proc") else {
        return Vec::new();
    };
    entries
        .flatten()
        .filter_map(|entry| {
            let pid = entry.file_name().to_string_lossy().into_owned();
            if !pid.bytes().all(|b| b.is_ascii_digit()) {
                return None;
            }
            let comm = fs::read_to_string(entry.path().join("comm")).ok()?;
            if comm.trim() != "swaybg" {
                return None;
            }
            let env = fs::read(entry.path().join("environ")).ok()?;
            env.split(|b| *b == 0)
                .any(|s| s == tag.as_bytes())
                .then_some(pid)
        })
        .collect()
}

pub fn show(path: &str) -> Result<(), String> {
    if path.is_empty() {
        return Ok(());
    }
    let old = running();
    let mut child = Command::new("swaybg")
        .env(
            "IGRIS_WALLPAPER",
            std::env::var("WAYLAND_DISPLAY").unwrap_or_default(),
        )
        .args(["-m", "fill", "-i", path])
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .process_group(0)
        .spawn()
        .map_err(|e| format!("cannot start swaybg: {e}"))?;
    thread::sleep(Duration::from_millis(250));
    if let Ok(Some(status)) = child.try_wait() {
        return Err(format!("swaybg exited early: {status}"));
    }
    stop(&old);
    Ok(())
}

pub fn hide() {
    stop(&running());
}

fn stop(old: &[String]) {
    if !old.is_empty() {
        let _ = Command::new("kill")
            .args(old)
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status();
    }
}

const IMAGES: [&str; 4] = ["jpg", "jpeg", "png", "webp"];

pub fn folder(settings: &str, env: Option<&str>, home: &Path) -> PathBuf {
    let key = "\"wallpaperDir\"";
    let custom = settings.find(key).and_then(|at| {
        let rest = &settings[at + key.len()..];
        let start = rest.find('"')? + 1;
        let end = rest[start..].find('"')? + start;
        let value = &rest[start..end];
        (!value.is_empty()).then(|| PathBuf::from(value))
    });
    custom
        .or_else(|| env.filter(|e| !e.is_empty()).map(PathBuf::from))
        .unwrap_or_else(|| home.join("Pictures/Wallpapers"))
}

pub fn list(dir: &Path) -> Vec<PathBuf> {
    let Ok(entries) = fs::read_dir(dir) else {
        return Vec::new();
    };
    let mut files: Vec<PathBuf> = entries
        .flatten()
        .map(|e| e.path())
        .filter(|p| {
            p.extension()
                .and_then(|e| e.to_str())
                .is_some_and(|e| IMAGES.contains(&e.to_ascii_lowercase().as_str()))
        })
        .collect();
    files.sort();
    files
}

pub fn pick(files: &[PathBuf], current: &str, how: &str) -> Option<PathBuf> {
    if files.is_empty() {
        return None;
    }
    let index = files.iter().position(|p| p.to_string_lossy() == current);
    let next = match how {
        "next" => index.map_or(0, |i| (i + 1) % files.len()),
        "prev" => index.map_or(files.len() - 1, |i| (i + files.len() - 1) % files.len()),
        _ => {
            let seed = SystemTime::now()
                .duration_since(UNIX_EPOCH)
                .map(|d| d.subsec_nanos() as usize)
                .unwrap_or(0);
            let mut choice = seed % files.len();
            if Some(choice) == index && files.len() > 1 {
                choice = (choice + 1) % files.len();
            }
            choice
        }
    };
    files.get(next).cloned()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn files() -> Vec<PathBuf> {
        ["/w/a.png", "/w/b.jpg", "/w/c.webp"]
            .iter()
            .map(PathBuf::from)
            .collect()
    }

    #[test]
    fn steps_wrap_around() {
        assert_eq!(
            pick(&files(), "/w/c.webp", "next").unwrap(),
            PathBuf::from("/w/a.png")
        );
        assert_eq!(
            pick(&files(), "/w/a.png", "prev").unwrap(),
            PathBuf::from("/w/c.webp")
        );
        assert_eq!(
            pick(&files(), "/elsewhere.png", "next").unwrap(),
            PathBuf::from("/w/a.png")
        );
    }

    #[test]
    fn random_avoids_current() {
        for _ in 0..50 {
            assert_ne!(
                pick(&files(), "/w/b.jpg", "random").unwrap(),
                PathBuf::from("/w/b.jpg")
            );
        }
    }

    #[test]
    fn reads_folder_setting() {
        let home = Path::new("/home/u");
        assert_eq!(
            folder("{\"wallpaperDir\": \"/data/walls\"}", Some("/env"), home),
            PathBuf::from("/data/walls")
        );
        assert_eq!(
            folder("{\"wallpaperDir\": \"\"}", Some("/env"), home),
            PathBuf::from("/env")
        );
        assert_eq!(
            folder("", None, home),
            PathBuf::from("/home/u/Pictures/Wallpapers")
        );
    }
}
