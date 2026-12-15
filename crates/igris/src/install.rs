use crate::paths::Paths;
use crate::theme::State;
use std::env;
use std::fs;
use std::os::unix::fs::symlink;
use std::path::{Path, PathBuf};
use std::process::Command;
use std::time::{SystemTime, UNIX_EPOCH};

fn link(source: &Path, target: &Path) -> Result<(), String> {
    if let Ok(current) = fs::read_link(target) {
        if current == source {
            return Ok(());
        }
        fs::remove_file(target).map_err(|e| format!("cannot replace {}: {e}", target.display()))?;
    } else if target.exists() {
        let stamp = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .map(|d| d.as_secs())
            .unwrap_or(0);
        let backup = PathBuf::from(format!("{}.backup-{stamp}", target.display()));
        fs::rename(target, &backup)
            .map_err(|e| format!("cannot back up {}: {e}", target.display()))?;
        println!("backup  {}", backup.display());
    }
    if let Some(parent) = target.parent() {
        fs::create_dir_all(parent)
            .map_err(|e| format!("cannot create {}: {e}", parent.display()))?;
    }
    symlink(source, target).map_err(|e| format!("cannot link {}: {e}", target.display()))?;
    println!("link    {} -> {}", target.display(), source.display());
    Ok(())
}

fn qsb() -> String {
    let bundled = "/usr/lib/qt6/bin/qsb";
    if Path::new(bundled).exists() {
        bundled.into()
    } else {
        "qsb".into()
    }
}

fn shaders(root: &Path) -> Result<(), String> {
    let dir = root.join("shell/shaders");
    let Ok(entries) = fs::read_dir(&dir) else {
        return Ok(());
    };
    let tool = qsb();
    for entry in entries.flatten() {
        let path = entry.path();
        let ext = path.extension().and_then(|e| e.to_str()).unwrap_or("");
        if ext != "frag" && ext != "vert" {
            continue;
        }
        let out = PathBuf::from(format!("{}.qsb", path.display()));
        let status = Command::new(&tool)
            .args(["--qt6", "-o"])
            .arg(&out)
            .arg(&path)
            .status()
            .map_err(|e| format!("cannot run {tool}: {e}"))?;
        if !status.success() {
            return Err(format!("shader failed: {}", path.display()));
        }
        println!("shader  {}", out.display());
    }
    Ok(())
}

fn binary(paths: &Paths) -> Result<(), String> {
    let exe = env::current_exe().map_err(|e| e.to_string())?;
    let target = paths.home.join(".local/bin/igris");
    if exe == target {
        return Ok(());
    }
    if let Some(parent) = target.parent() {
        fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    }
    let _ = fs::remove_file(&target);
    fs::copy(&exe, &target).map_err(|e| format!("cannot copy binary: {e}"))?;
    println!("binary  {}", target.display());
    Ok(())
}

const SOURCE: &str = "[ -f ~/.config/igris/igris.bash ] && . ~/.config/igris/igris.bash";

fn bashrc(home: &Path) -> Result<(), String> {
    let file = home.join(".bashrc");
    let text = fs::read_to_string(&file).unwrap_or_default();
    if text.contains(SOURCE) {
        return Ok(());
    }
    let mut next = text;
    if !next.is_empty() && !next.ends_with('\n') {
        next.push('\n');
    }
    next.push_str(SOURCE);
    next.push('\n');
    fs::write(&file, next).map_err(|e| format!("cannot update {}: {e}", file.display()))?;
    println!("source  ~/.config/igris/igris.bash from {}", file.display());
    Ok(())
}

fn links(paths: &Paths) -> Vec<(PathBuf, PathBuf)> {
    let root = &paths.root;
    let config = &paths.config;
    vec![
        (root.join("config/sway"), config.join("sway")),
        (root.join("config/foot"), config.join("foot")),
        (root.join("config/nvim"), config.join("nvim")),
        (root.join("config/fastfetch"), config.join("fastfetch")),
        (root.join("config/mpv"), config.join("mpv")),
        (
            root.join("config/bash/igris.bash"),
            config.join("igris/igris.bash"),
        ),
        (paths.generated.join("imv"), config.join("imv/config")),
        (
            root.join("config/xdg-desktop-portal-wlr"),
            config.join("xdg-desktop-portal-wlr"),
        ),
        (
            root.join("config/environment/igris.conf"),
            config.join("environment.d/igris.conf"),
        ),
        (
            root.join("config/btop/btop.conf"),
            config.join("btop/btop.conf"),
        ),
        (
            paths.generated.join("btop.theme"),
            config.join("btop/themes/igris.theme"),
        ),
        (root.join("shell"), config.join("quickshell/igris")),
        (
            root.join("config/systemd/igris.service"),
            config.join("systemd/user/igris.service"),
        ),
        (
            root.join("config/systemd/igris-clipboard@.service"),
            config.join("systemd/user/igris-clipboard@.service"),
        ),
        (
            root.join("config/systemd/sway-session.target"),
            config.join("systemd/user/sway-session.target"),
        ),
        (
            paths.generated.join("qt6ct.conf"),
            config.join("qt5ct/qt5ct.conf"),
        ),
        (
            paths.generated.join("qt6ct.conf"),
            config.join("qt6ct/qt6ct.conf"),
        ),
        (
            paths.generated.join("qt6ct-colors.conf"),
            config.join("qt6ct/colors/igris.conf"),
        ),
        (
            paths.generated.join("gtk-settings.ini"),
            config.join("gtk-3.0/settings.ini"),
        ),
        (
            paths.generated.join("gtk-settings.ini"),
            config.join("gtk-4.0/settings.ini"),
        ),
        (
            paths.generated.join("gtk3.css"),
            config.join("gtk-3.0/gtk.css"),
        ),
        (
            paths.generated.join("gtk.css"),
            config.join("gtk-4.0/gtk.css"),
        ),
    ]
}

fn backup(target: &Path) -> Option<PathBuf> {
    let name = target.file_name()?.to_string_lossy().into_owned();
    let prefix = format!("{name}.backup-");
    fs::read_dir(target.parent()?)
        .ok()?
        .flatten()
        .filter(|e| e.file_name().to_string_lossy().starts_with(&prefix))
        .map(|e| e.path())
        .max()
}

pub fn remove(paths: &Paths) -> Result<(), String> {
    crate::hide::remove(&paths.home.join(".local/share/applications"));
    let _ = Command::new("systemctl")
        .args(["--user", "disable", "igris.service"])
        .stderr(std::process::Stdio::null())
        .status();
    for (source, target) in links(paths) {
        if fs::read_link(&target).ok().as_deref() != Some(source.as_path()) {
            continue;
        }
        fs::remove_file(&target).map_err(|e| format!("cannot remove {}: {e}", target.display()))?;
        println!("unlink  {}", target.display());
        if let Some(old) = backup(&target) {
            fs::rename(&old, &target)
                .map_err(|e| format!("cannot restore {}: {e}", old.display()))?;
            println!("restore {}", target.display());
        }
    }
    let rc = paths.home.join(".bashrc");
    if let Ok(text) = fs::read_to_string(&rc)
        && text.contains(SOURCE)
    {
        let kept: Vec<&str> = text.lines().filter(|l| l.trim() != SOURCE).collect();
        fs::write(&rc, kept.join("\n") + "\n")
            .map_err(|e| format!("cannot update {}: {e}", rc.display()))?;
        println!("clean   {}", rc.display());
    }
    let _ = Command::new("systemctl")
        .args(["--user", "daemon-reload"])
        .status();
    println!(
        "done    the theme state in {} and ~/.local/bin/igris are kept",
        paths.state.display()
    );
    Ok(())
}

fn folders(paths: &Paths) -> Result<(), String> {
    let file = paths.config.join("user-dirs.dirs");
    if file.symlink_metadata().is_ok() {
        return Ok(());
    }
    let mut entries = String::new();
    for name in [
        "Desktop",
        "Documents",
        "Downloads",
        "Music",
        "Pictures",
        "Videos",
        "Templates",
        "Public",
    ] {
        if paths.home.join(name).is_dir() {
            let key = match name {
                "Downloads" => "DOWNLOAD".into(),
                "Public" => "PUBLICSHARE".into(),
                _ => name.to_uppercase(),
            };
            entries.push_str(&format!("XDG_{key}_DIR=\"$HOME/{name}\"\n"));
        }
    }
    if !entries.is_empty() {
        use std::io::Write;
        fs::File::create_new(&file)
            .and_then(|mut f| f.write_all(entries.as_bytes()))
            .map_err(|e| format!("cannot write {}: {e}", file.display()))?;
    }
    Ok(())
}

pub fn run(paths: &Paths) -> Result<(), String> {
    State::load(paths).apply(paths)?;
    shaders(&paths.root)?;
    for (source, target) in &links(paths) {
        if (source.ends_with("gtk-settings.ini") || target.ends_with("qt5ct.conf"))
            && target.symlink_metadata().is_ok()
            && fs::read_link(target).as_deref().ok() != Some(source.as_path())
        {
            println!("keep    {}", target.display());
            continue;
        }
        link(source, target)?;
    }
    folders(paths)?;
    binary(paths)?;
    bashrc(&paths.home)?;
    crate::defaults::fill(&paths.config);
    crate::hide::apply(&paths.home.join(".local/share/applications"));
    for (key, value) in [
        ("document-font-name", "Inter 11"),
        ("monospace-font-name", "JetBrains Mono 11"),
        ("cursor-theme", "Adwaita"),
        ("cursor-size", "24"),
    ] {
        crate::theme::quiet(
            "gsettings",
            &["set", "org.gnome.desktop.interface", key, value],
        );
    }
    let _ = Command::new("systemctl")
        .args(["--user", "daemon-reload"])
        .status();
    let _ = Command::new("systemctl")
        .args(["--user", "enable", "foot-server.socket", "igris.service"])
        .stderr(std::process::Stdio::null())
        .status();
    println!("done    reload sway with super+shift+c");
    Ok(())
}
