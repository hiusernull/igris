use crate::paths::Paths;
use crate::style::Style;
use crate::theme::{self, State};
use crate::{json, sway, wallpaper, windows};
use std::fs::{self, File};
use std::io::{self, Write};
use std::path::Path;
use std::process::{Command, Stdio};
use std::time::Duration;

pub fn writer(paths: &Paths) -> Result<File, String> {
    fs::create_dir_all(&paths.state).map_err(|e| e.to_string())?;
    let file = File::options()
        .create(true)
        .append(true)
        .open(paths.state.join("theme.lock"))
        .map_err(|e| format!("cannot open theme lock: {e}"))?;
    file.lock().map_err(|e| format!("cannot lock theme: {e}"))?;
    Ok(file)
}

pub fn login(paths: &Paths) -> Result<(), String> {
    let socket = std::env::var("SWAYSOCK").map_err(|_| "no active Sway session")?;
    let marker = paths.state.join("session");
    if fs::read_to_string(&marker).as_deref().ok() != Some(&socket) {
        theme::write(&paths.state.join("locked"), "0")?;
        theme::write(&marker, &socket)?;
    } else if locked(paths) {
        return Err("session is locked".into());
    }
    Ok(())
}

fn locked(paths: &Paths) -> bool {
    fs::read_to_string(paths.state.join("locked")).is_ok_and(|s| s.trim() == "1")
}

fn previous(saved: &Path) -> Style {
    fs::read_to_string(saved)
        .ok()
        .and_then(|s| Style::parse(&s))
        .filter(|style| *style != Style::Terminal)
        .unwrap_or(Style::Windows)
}

fn service(start: bool) -> Result<(), String> {
    let mut cmd = Command::new("systemctl");
    cmd.arg("--user");
    if start {
        cmd.args(["start", "sway-session.target", "igris.service"]);
    } else {
        cmd.args(["stop", "igris.service"]);
    }
    if cmd.status().is_ok_and(|s| s.success()) {
        Ok(())
    } else {
        Err("could not change the Igris user service".into())
    }
}

fn open(paths: &Paths, help: bool) -> Result<u32, String> {
    let mut command = Command::new("foot");
    command
        .current_dir(&paths.home)
        .env("IGRIS_TERMINAL", "1")
        .args(["-o", "colors-dark.alpha=1.0", "-o", "main.pad=6x4"]);
    if help {
        command.arg("-T").arg("Terminal shortcuts");
        command
            .arg(std::env::current_exe().map_err(|e| e.to_string())?)
            .args(["terminal", "guide"]);
    }
    let mut child = command
        .stdin(Stdio::null())
        .spawn()
        .map_err(|e| format!("cannot open Foot: {e}"))?;
    std::thread::sleep(Duration::from_millis(160));
    if let Some(status) = child.try_wait().map_err(|e| e.to_string())? {
        return Err(format!("Foot closed during startup: {status}"));
    }
    Ok(child.id())
}

pub fn start(paths: &Paths) -> Result<(), String> {
    open(paths, false).map(|_| ())
}

fn occupied(spaces: &[json::Value], windows: &[windows::Window]) -> bool {
    let focused = spaces.iter().find(|s| s.flag("focused"));
    windows.iter().any(|w| {
        !w.minimized
            && (w.focused
                || spaces.iter().any(|s| {
                    s.str("name") == w.workspace
                        && (s.flag("focused") || (focused.is_none() && s.flag("visible")))
                }))
    })
}

fn place(pid: u32, number: i32) -> Result<(), String> {
    let command = format!("[pid={pid}] move container to workspace number {number}");
    for _ in 0..40 {
        let reply = sway::run(&command)?;
        if matches!(json::parse(&reply), Some(json::Value::Arr(items)) if items.first().is_some_and(|item| item.flag("success")))
        {
            sway::run(&format!("workspace number {number}; [pid={pid}] focus"))?;
            return Ok(());
        }
        std::thread::sleep(Duration::from_millis(50));
    }
    Err("could not move the new Foot window to a free workspace".into())
}

fn activate(paths: &Paths, state: &State, old: Style) -> Result<(), String> {
    state.apply(paths)?;
    if old == state.style || std::env::var_os("SWAYSOCK").is_none() {
        return Ok(());
    }
    if state.style == Style::Terminal {
        let Some(json::Value::Arr(spaces)) = json::parse(&sway::workspaces()?) else {
            return Err("sway: unreadable workspaces".into());
        };
        let separate = occupied(&spaces, &windows::list()?);
        let pid = open(paths, false)?;
        if separate {
            let number = (1..)
                .find(|n| !spaces.iter().any(|s| s.num("num") == *n as f64))
                .unwrap();
            place(pid, number)?;
        }
        service(false)?;
        wallpaper::hide();
    } else if old == Style::Terminal {
        theme::quiet(
            "dbus-update-activation-environment",
            &[
                "--systemd",
                "SWAYSOCK",
                "WAYLAND_DISPLAY",
                "XDG_CURRENT_DESKTOP=sway",
            ],
        );
        service(true)?;
        if Path::new(&state.wallpaper).is_file() {
            wallpaper::show(&state.wallpaper)?;
        }
    }
    Ok(())
}

pub fn change(paths: &Paths, mut state: State, name: &str) -> Result<(), String> {
    if locked(paths) {
        return Err("unlock the session before changing profiles".into());
    }
    let saved = paths.state.join("graphical");
    let old = state.style;
    state.style = match name {
        "return" if old == Style::Terminal => previous(&saved),
        "return" => return Ok(()),
        _ => Style::parse(name).ok_or_else(|| format!("unknown style: {name}"))?,
    };
    if old != Style::Terminal && state.style == Style::Terminal {
        theme::write(&saved, old.name())?;
    }
    if let Err(error) = activate(paths, &state, old) {
        let returning = old == Style::Terminal && state.style != old;
        state.style = old;
        state
            .apply(paths)
            .map_err(|e| format!("{error}; could not restore {}: {e}", old.name()))?;
        if returning && std::env::var_os("SWAYSOCK").is_some() {
            service(false)?;
        }
        return Err(error);
    }
    Ok(())
}

fn guide(paths: &Paths) -> Result<(), String> {
    let keys = fs::read_to_string(paths.generated.join("keys")).map_err(|e| e.to_string())?;
    let base = fs::read_to_string(paths.config.join("sway/config")).map_err(|e| e.to_string())?;
    println!("\n  Terminal    ·    Super shortcuts\n");
    for line in base.lines().chain(keys.lines()) {
        let Some(binding) = line.strip_prefix("bindsym $mod+") else {
            continue;
        };
        let Some((combo, action)) = binding.split_once(' ') else {
            continue;
        };
        let description = match action {
            "exec $term" => "Open terminal",
            "exec $igris terminal help" => "Show this guide",
            "exec $igris terminal lock" => "Lock session",
            "exec $igris style return" => "Return to graphical desktop",
            "kill" => "Close window",
            "exec $igris window resize" => "Free resize with Super + right drag",
            "exec $igris window minimize" => "Minimize window",
            "exec $igris window restore" => "Restore last minimized window",
            "fullscreen" => "Toggle fullscreen",
            "mode \"resize\"" => "Resize with arrows, then Enter",
            "splitv" => "Split vertically",
            "splith" => "Split horizontally",
            "workspace back_and_forth" => "Previous workspace",
            "workspace number 1" => "Switch workspace (1–0)",
            "move container to workspace number 1" => "Send to workspace (1–0)",
            "focus left" if combo == "Left" => "Focus with arrows",
            "move left" if combo == "Shift+Left" => "Move with Shift and arrows",
            _ => continue,
        };
        println!("  {:<20} {description}", combo.to_uppercase());
    }
    print!("\n  Press Enter to close ");
    io::stdout().flush().map_err(|e| e.to_string())?;
    io::stdin()
        .read_line(&mut String::new())
        .map_err(|e| e.to_string())?;
    Ok(())
}

pub fn terminal(paths: &Paths, action: &str) -> Result<(), String> {
    match action {
        "open" => start(paths),
        "help" => open(paths, true).map(|_| ()),
        "guide" => guide(paths),
        "lock" => {
            let guard = writer(paths)?;
            if State::load(paths).style != Style::Terminal || locked(paths) {
                return Err("terminal session unavailable".into());
            }
            let marker = paths.state.join("locked");
            theme::write(&marker, "1")?;
            drop(guard);
            let result = Command::new("swaylock").args(["-c", "101215"]).status();
            theme::write(&marker, "0")?;
            if result
                .map_err(|e| format!("cannot launch swaylock: {e}"))?
                .success()
            {
                Ok(())
            } else {
                Err("swaylock exited unsuccessfully".into())
            }
        }
        _ => Err("usage: igris terminal open|help|lock".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn a_settings_overlay_can_hold_focus_above_an_occupied_workspace() {
        let tree = json::parse(r#"{"nodes":[{"name":"HEADLESS-1","nodes":[{"type":"workspace","name":"1","nodes":[{"id":5,"pid":42,"app_id":"foot","focused":false}]}]}]}"#).unwrap();
        let clients = windows::collect(&tree);
        let space = |name: &str, focused: bool| {
            json::parse(&format!(
                r#"{{"name":"{name}","visible":true,"focused":{focused}}}"#
            ))
            .unwrap()
        };
        assert!(occupied(&[space("1", false)], &clients));
        assert!(occupied(&[space("1", true)], &clients));
        assert!(!occupied(&[space("1", false), space("2", true)], &clients));
        assert!(!occupied(&[space("1", true)], &[]));
    }

    #[test]
    fn terminal_has_square_edges_and_no_gaps() {
        let style = Style::Terminal;
        assert_eq!(Style::parse(style.name()), Some(style));
        assert_eq!((style.radius(), style.control(), style.gaps()), (0, 0, 0));
        assert_eq!(Style::parse("hypr"), Some(Style::Hyprland));
    }
}
