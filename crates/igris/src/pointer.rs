use crate::cursors;
use crate::paths::Paths;
use crate::sway;
use std::fs;

pub fn line(theme: &str, size: u32) -> String {
    format!("seat * xcursor_theme {theme} {size}")
}

fn theme(paths: &Paths, windows: bool) -> &'static str {
    if windows && cursors::ready(paths) {
        cursors::THEME
    } else {
        "Adwaita"
    }
}

fn windows(paths: &Paths) -> bool {
    fs::read_to_string(paths.state.join("style"))
        .is_ok_and(|s| matches!(s.trim(), "windows" | "2000"))
}

pub fn parse(text: &str) -> u32 {
    text.split_whitespace()
        .last()
        .and_then(|s| s.parse().ok())
        .unwrap_or(24)
}

pub fn ensure(paths: &Paths, windows: bool) {
    let file = paths.state.join("pointer");
    if windows && !cursors::ready(paths) {
        let _ = cursors::write(&cursors::home(paths));
    }
    let saved = fs::read_to_string(&file).unwrap_or_default();
    let wanted = theme(paths, windows);
    if saved.trim().is_empty() && wanted == "Adwaita" {
        if !file.exists() {
            let _ = fs::write(file, "");
        }
        return;
    }
    let next = line(wanted, parse(&saved)) + "\n";
    if next != saved {
        let _ = fs::write(file, next);
    }
}

pub fn run(paths: &Paths, args: &[String]) -> Result<(), String> {
    let file = paths.state.join("pointer");
    match args.first() {
        None => {
            println!("{}", parse(&fs::read_to_string(&file).unwrap_or_default()));
            Ok(())
        }
        Some(size) => {
            let size: u32 = size
                .parse()
                .ok()
                .filter(|s| (16..=128).contains(s))
                .ok_or("size must be between 16 and 128")?;
            let _ = fs::create_dir_all(&paths.state);
            let text = line(theme(paths, windows(paths)), size);
            fs::write(&file, text.clone() + "\n").map_err(|e| e.to_string())?;
            sway::run(&text).map(|_| ())
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_the_saved_size() {
        assert_eq!(parse(&line("Igris", 48)), 48);
        assert_eq!(parse(""), 24);
    }
}
