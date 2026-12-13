use crate::json::quote;
use image::imageops::FilterType;
use std::fs;
use std::path::Path;
use std::process::Command;

pub fn square(width: u32, height: u32) -> (u32, u32, u32) {
    let side = width.min(height);
    ((width - side) / 2, (height - side) / 2, side)
}

pub fn passwd_name(line: &str) -> &str {
    line.split(':')
        .nth(4)
        .and_then(|g| g.split(',').next())
        .unwrap_or("")
}

fn face(home: &Path, source: &str) -> Result<(), String> {
    let image = image::open(source).map_err(|e| format!("cannot read {source}: {e}"))?;
    let (x, y, side) = square(image.width(), image.height());
    let image = image.crop_imm(x, y, side, side);
    let image = if side > 448 {
        image.resize_exact(448, 448, FilterType::Lanczos3)
    } else {
        image
    };
    let target = home.join(".face");
    let staged = home.join(".face.new.png");
    image
        .to_rgb8()
        .save_with_format(&staged, image::ImageFormat::Png)
        .map_err(|e| format!("cannot write picture: {e}"))?;
    fs::rename(&staged, &target).map_err(|e| format!("cannot write picture: {e}"))
}

pub fn run(home: &Path, args: &[String]) -> Result<(), String> {
    match (args.first().map(String::as_str), args.get(1)) {
        (None, _) => {
            let user = std::env::var("USER").unwrap_or_default();
            let out = Command::new("getent")
                .args(["passwd", &user])
                .output()
                .map(|o| String::from_utf8_lossy(&o.stdout).to_string())
                .unwrap_or_default();
            let groups = Command::new("id")
                .arg("-Gn")
                .output()
                .map(|o| String::from_utf8_lossy(&o.stdout).to_string())
                .unwrap_or_default();
            let admin = groups
                .split_whitespace()
                .any(|g| g == "wheel" || g == "sudo");
            let host = fs::read_to_string("/etc/hostname").unwrap_or_default();
            println!(
                "{{\"user\":{},\"name\":{},\"admin\":{admin},\"host\":{}}}",
                quote(&user),
                quote(passwd_name(out.trim())),
                quote(host.trim())
            );
            Ok(())
        }
        (Some("face"), Some(source)) => face(home, source),
        (Some("face"), None) => {
            let target = home.join(".face");
            if target.exists() {
                fs::remove_file(target).map_err(|e| e.to_string())?;
            }
            Ok(())
        }
        _ => Err("usage: igris account [face [<image>]]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn crops_to_the_middle_square() {
        assert_eq!(square(1920, 1080), (420, 0, 1080));
        assert_eq!(square(300, 500), (0, 100, 300));
    }

    #[test]
    fn reads_the_full_name() {
        assert_eq!(
            passwd_name("ada:x:1000:1000:Ada Lovelace,,,:/home/ada:/bin/bash"),
            "Ada Lovelace"
        );
        assert_eq!(passwd_name("null:x:1000:1000::/home/null:/bin/bash"), "");
    }
}
