use crate::color::Rgb;
use std::io::Write;
use std::process::{Command, Stdio};

fn output(program: &str, args: &[&str]) -> Result<Vec<u8>, String> {
    let out = Command::new(program)
        .args(args)
        .stderr(Stdio::null())
        .output()
        .map_err(|e| format!("cannot run {program}: {e}"))?;
    if !out.status.success() {
        return Err(format!("{program} was cancelled"));
    }
    Ok(out.stdout)
}

pub fn pixel(ppm: &[u8]) -> Option<Rgb> {
    let mut fields = 0;
    let mut at = 0;
    while fields < 4 {
        while ppm.get(at)?.is_ascii_whitespace() {
            at += 1;
        }
        if *ppm.get(at)? == b'#' {
            while *ppm.get(at)? != b'\n' {
                at += 1;
            }
            continue;
        }
        while !ppm.get(at)?.is_ascii_whitespace() {
            at += 1;
        }
        fields += 1;
    }
    if !ppm.starts_with(b"P6") {
        return None;
    }
    let data = ppm.get(at + 1..at + 4)?;
    Some(Rgb(data[0], data[1], data[2]))
}

pub fn run() -> Result<Rgb, String> {
    let point = output("slurp", &["-p", "-b", "#00000000"])?;
    let point = String::from_utf8_lossy(&point).trim().to_string();
    let shot = output("grim", &["-g", &point, "-t", "ppm", "-"])?;
    let rgb = pixel(&shot).ok_or("cannot read the captured pixel")?;
    let hex = rgb.hex();
    if let Ok(mut child) = Command::new("wl-copy").stdin(Stdio::piped()).spawn() {
        if let Some(stdin) = child.stdin.as_mut() {
            let _ = stdin.write_all(hex.as_bytes());
        }
        let _ = child.wait();
    }
    let _ = Command::new("notify-send")
        .args(["-a", "Color", "Color copied", &hex])
        .status();
    Ok(rgb)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_first_pixel() {
        let mut ppm = b"P6\n# grim\n1 1\n255\n".to_vec();
        ppm.extend([12, 200, 99]);
        assert_eq!(pixel(&ppm), Some(Rgb(12, 200, 99)));
    }

    #[test]
    fn rejects_other_formats() {
        assert_eq!(pixel(b"P3\n1 1\n255\n1 2 3"), None);
        assert_eq!(pixel(b"P6\n1 1"), None);
    }
}
