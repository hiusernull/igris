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

pub fn entry(id: &str) -> Option<std::path::PathBuf> {
    let home = std::env::var("HOME").unwrap_or_default();
    let data = std::env::var("XDG_DATA_HOME").unwrap_or(format!("{home}/.local/share"));
    let dirs = std::env::var("XDG_DATA_DIRS").unwrap_or("/usr/local/share:/usr/share".into());
    let name = if id.ends_with(".desktop") {
        id.to_string()
    } else {
        format!("{id}.desktop")
    };
    std::iter::once(data)
        .chain(dirs.split(':').map(str::to_string))
        .chain([
            "/var/lib/flatpak/exports/share".to_string(),
            format!("{home}/.local/share/flatpak/exports/share"),
        ])
        .map(|d| std::path::Path::new(&d).join("applications").join(&name))
        .find(|p| p.exists())
}

pub fn uninstall(id: &str) -> String {
    let Some(path) = entry(id) else {
        return format!("no desktop entry for {id}");
    };
    let real = std::fs::canonicalize(&path).unwrap_or(path.clone());
    if real.to_string_lossy().contains("/flatpak/") {
        let app = id.trim_end_matches(".desktop").to_string();
        return term(&["flatpak".into(), "uninstall".into(), app]);
    }
    let owner = Command::new("pacman")
        .arg("-Qoq")
        .arg(&real)
        .output()
        .ok()
        .filter(|o| o.status.success())
        .map(|o| String::from_utf8_lossy(&o.stdout).trim().to_string());
    match owner {
        Some(package) if !package.is_empty() => {
            term(&["sudo".into(), "pacman".into(), "-Rns".into(), package])
        }
        _ => format!("{} is not owned by a package", real.display()),
    }
}

pub fn locate(id: &str) -> String {
    match entry(id).and_then(|p| p.parent().map(|d| d.to_string_lossy().to_string())) {
        Some(dir) => exec("xdg-open", &[dir]),
        None => format!("no desktop entry for {id}"),
    }
}
