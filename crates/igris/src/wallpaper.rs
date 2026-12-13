use std::fs;
use std::os::unix::process::CommandExt;
use std::process::{Command, Stdio};
use std::thread;
use std::time::Duration;

fn running() -> Vec<String> {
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
            (comm.trim() == "swaybg").then_some(pid)
        })
        .collect()
}

pub fn show(path: &str) -> Result<(), String> {
    if path.is_empty() {
        return Ok(());
    }
    let old = running();
    Command::new("swaybg")
        .args(["-m", "fill", "-i", path])
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .process_group(0)
        .spawn()
        .map_err(|e| format!("cannot start swaybg: {e}"))?;
    if !old.is_empty() {
        thread::sleep(Duration::from_millis(250));
        let _ = Command::new("kill")
            .args(&old)
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .status();
    }
    Ok(())
}
