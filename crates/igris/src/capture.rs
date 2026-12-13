use std::io::Write;
use std::os::unix::process::CommandExt;
use std::path::Path;
use std::process::{Command, ExitCode, Stdio};

fn output(program: &str, args: &[&str], input: Option<&str>) -> Option<String> {
    let mut child = Command::new(program)
        .args(args)
        .stdin(if input.is_some() {
            Stdio::piped()
        } else {
            Stdio::inherit()
        })
        .stdout(Stdio::piped())
        .spawn()
        .ok()?;
    if let Some(text) = input {
        child.stdin.take()?.write_all(text.as_bytes()).ok()?;
    }
    let out = child.wait_with_output().ok()?;
    out.status
        .success()
        .then(|| String::from_utf8_lossy(&out.stdout).trim().to_string())
}

fn prepare(file: &str) -> bool {
    Path::new(file)
        .parent()
        .is_none_or(|dir| std::fs::create_dir_all(dir).is_ok())
}

fn ok(program: &str, args: &[&str]) -> bool {
    Command::new(program)
        .args(args)
        .status()
        .is_ok_and(|s| s.success())
}

pub fn shot(file: &str, mode: &str, extra: &str) -> ExitCode {
    if !prepare(file) {
        return ExitCode::from(1);
    }
    let taken = match mode {
        "region" | "window" => {
            let area = if mode == "region" {
                output("slurp", &["-d"], None)
            } else {
                output("slurp", &["-r"], Some(extra))
            };
            let Some(area) = area else {
                return ExitCode::from(2);
            };
            ok("grim", &["-g", &area, file])
        }
        "screen" => ok("grim", &["-o", extra, file]),
        _ => false,
    };
    if !taken {
        return ExitCode::from(1);
    }
    if let Ok(image) = std::fs::File::open(file) {
        let _ = Command::new("wl-copy")
            .args(["--type", "image/png"])
            .stdin(image)
            .status();
    }
    let hint = format!("string:image-path:{file}");
    let _ = Command::new("notify-send")
        .args([
            "-a",
            "Screenshot",
            "-i",
            file,
            "-h",
            &hint,
            "Screenshot saved",
            file,
        ])
        .status();
    ExitCode::SUCCESS
}

pub fn record(file: &str, mode: &str, output_name: &str) -> ExitCode {
    if !prepare(file) {
        return ExitCode::from(1);
    }
    let mut recorder = Command::new("wf-recorder");
    recorder.arg("-y");
    match mode {
        "region" => {
            let Some(area) = output("slurp", &["-d"], None) else {
                return ExitCode::from(2);
            };
            recorder.args(["-g", &area]);
        }
        "screen" => {
            recorder.args(["-o", output_name]);
        }
        _ => return ExitCode::from(1),
    }
    println!("start");
    let _ = std::io::stdout().flush();
    let error = recorder.args(["-f", file]).exec();
    eprintln!("igris: wf-recorder: {error}");
    ExitCode::from(1)
}
