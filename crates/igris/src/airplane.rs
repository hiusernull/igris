use std::fs::{self, OpenOptions};
use std::io::Write;

const CHANGE_ALL: u8 = 3;

pub fn event(block: bool) -> [u8; 8] {
    [0, 0, 0, 0, 0, CHANGE_ALL, block as u8, 0]
}

pub fn blocked(states: &[bool]) -> bool {
    !states.is_empty() && states.iter().all(|s| *s)
}

fn states() -> Vec<bool> {
    let Ok(dir) = fs::read_dir("/sys/class/rfkill") else {
        return Vec::new();
    };
    dir.flatten()
        .filter_map(|d| fs::read_to_string(d.path().join("soft")).ok())
        .map(|s| s.trim() == "1")
        .collect()
}

fn set(block: bool) -> Result<(), String> {
    OpenOptions::new()
        .write(true)
        .open("/dev/rfkill")
        .and_then(|mut f| f.write_all(&event(block)))
        .map_err(|e| format!("rfkill: {e}"))
}

pub fn run(args: &[String]) -> Result<(), String> {
    match args.first().map(String::as_str) {
        None => {
            let list = states();
            println!("{{\"on\":{},\"radios\":{}}}", blocked(&list), list.len());
            Ok(())
        }
        Some("on") => set(true),
        Some("off") => set(false),
        Some("toggle") => set(!blocked(&states())),
        _ => Err("usage: igris airplane [on | off | toggle]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn builds_the_rfkill_event() {
        assert_eq!(event(true), [0, 0, 0, 0, 0, 3, 1, 0]);
        assert_eq!(event(false)[6], 0);
    }

    #[test]
    fn airplane_needs_every_radio_off() {
        assert!(blocked(&[true, true]));
        assert!(!blocked(&[true, false]));
        assert!(!blocked(&[]));
    }
}
