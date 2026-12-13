use std::os::unix::process::CommandExt;
use std::process::{Command, Stdio};

fn exec(program: &str, args: &[String]) -> String {
    Command::new(program).args(args).exec().to_string()
}

pub fn run(dir: &str, command: &[String]) -> String {
    let Some((program, args)) = command.split_first() else {
        return "nothing to run".into();
    };
    Command::new(program)
        .args(args)
        .current_dir(dir)
        .stdin(Stdio::null())
        .exec()
        .to_string()
}

pub fn focus(app: &str, command: &[String]) -> String {
    let criteria = format!("[app_id=\"{app}\"] focus");
    let focused = Command::new("swaymsg")
        .arg(criteria)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .status()
        .is_ok_and(|s| s.success());
    if focused {
        return String::new();
    }
    match command.split_first() {
        Some((program, args)) => exec(program, args),
        None => "nothing to start".into(),
    }
}

pub fn term(command: &[String]) -> String {
    let held: Vec<String> = ["-H".to_string()]
        .into_iter()
        .chain(command.iter().cloned())
        .collect();
    let client = Command::new("footclient")
        .args(&held)
        .status()
        .is_ok_and(|s| s.success());
    if client {
        return String::new();
    }
    exec("foot", &held)
}

pub fn reveal(dir: &str) -> String {
    if let Err(e) = std::fs::create_dir_all(dir) {
        return e.to_string();
    }
    exec("xdg-open", &[dir.to_string()])
}
