use crate::paths::Paths;
use crate::sway;
use std::fs;

pub fn line(size: u32) -> String {
    format!("seat * xcursor_theme Adwaita {size}")
}

pub fn parse(text: &str) -> u32 {
    text.split_whitespace()
        .last()
        .and_then(|s| s.parse().ok())
        .unwrap_or(24)
}

pub fn ensure(paths: &Paths) {
    let file = paths.state.join("pointer");
    if !file.exists() {
        let _ = fs::write(file, "");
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
            fs::write(&file, line(size) + "\n").map_err(|e| e.to_string())?;
            sway::run(&line(size)).map(|_| ())
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_the_saved_size() {
        assert_eq!(parse(&line(48)), 48);
        assert_eq!(parse(""), 24);
    }
}
