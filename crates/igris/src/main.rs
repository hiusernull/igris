mod about;
mod account;
mod airplane;
mod brightness;
mod capture;
mod clip;
mod clock;
mod color;
mod cursors;
mod defaults;
mod doctor;
mod files;
mod fonts;
mod gradient;
mod hide;
mod icons;
mod install;
mod json;
mod jump;
mod launch;
mod layouts;
mod mouse;
mod net;
mod open;
mod outputs;
mod palette;
mod paths;
mod pick;
mod pointer;
mod printers;
mod privacy;
mod probe;
mod procs;
mod progress;
mod render;
mod sddm;
mod services;
mod session;
mod snap;
mod startup;
mod storage;
mod style;
mod sway;
mod theme;
mod thumbs;
mod updates;
mod wallpaper;
mod windows;

use color::{Oklch, Rgb};
use palette::Mode;
use paths::Paths;
use std::process::ExitCode;
use theme::State;

const USAGE: &str = "usage: igris <command>

commands:
  install                 link configs, build shaders, write the first theme
  uninstall               remove the links and bring back replaced configs
  wall <image> [mode]     set wallpaper and derive the theme from it
  wall next|prev|random   step through the wallpaper folder
  color <hex> [mode]      derive the theme from a single color
  gradient [mode]         paint a wallpaper from the current scheme
  pick [theme]            copy a color from the screen, or theme from it
  mode [dark|light]       switch or toggle the theme mode
  style [windows|2000|macos|gnome|kde|xp|hyprland|terminal|return]
                          set the design, return to the desktop, or print the design
  terminal open|help|lock open Foot, shortcuts or session lock
  brightness [list|up|down|set OUTPUT PERCENT]  read or adjust display brightness
  restore                 show the saved wallpaper, used at login
  scheme                  print the current scheme path
  doctor                  check tools and fonts the desktop uses
  sddm                    stage a login screen theme in the current colors

helpers the shell calls:
  shot <file> region|window|screen [rects|output]
  record <file> region|screen [output]
  clip decode <id> <file> | copy <id> | delete <line> | store | history [on|off]
  clip pin <id> | unpin <n> | paste <n>
  sensors | top cpu|memory | recent | jump <app id> | fonts
  storage [clean temp|trash|packages]
  open <text>             open a program, folder, document or website like Run
  net [up|down|forget <uuid> | files | import <file> | device connect|disconnect <name>]
  run <dir> <command...>  run with no stdin from a directory
  focus <app_id> <command...>  focus a window or start the app
  term <command...>       run in a held terminal
  reveal <dir>            create and open a folder
  snap <x> <y> <w> <h>    float the focused window into a screen zone (fractions), or snap tile
  windows                 list windows as JSON
  window minimize|restore|focus|resize|maximize [id]
                          control a window, defaulting to the active or last hidden one
  desktop show|new|close|restore
                          show the desktop, add or close a desktop, restore minimized windows
  raise <app> <title>     focus a window, restoring it when minimized
  remove <app id>         remove the package or flatpak that provides an app
  locate <app id>         open the folder holding an app's desktop entry
  files <query> [limit]   find files and folders in the home folder by name
  outputs save            keep the current display layout for the next session
  outputs project <mode>  show on pc, extend or second display only
  defaults [set <kind> <app>]
                          show or choose default apps (browser, mail, music, video, photos, text, files)
  airplane [on|off|toggle] show or switch every radio off
  privacy                 list apps using the camera or microphone now
  services [<action> <unit>] list user services or start, stop or restart one
  clock [zones | zone <name> | sync on|off]
                          show or change the time zone and time sync
  layouts [set <codes>]   show or choose keyboard layouts, such as tr,us
  account [face [<image>]] show the account or set or clear its picture
  pointer [<size>]        show or set the mouse pointer size
  cursors                 write the Igris pointer theme
  mouse [set <key> <value>]  mouse and touchpad: left speed scroll pad tap natural padspeed dwt
  printers [add|default|test|cancel <name>]  printers and their queues
  progress                follow app progress and badge updates as JSON lines
  about                   device and system specifications as JSON
  thumbs <dir> [width]    window thumbnails as <dir>/<id>.jpg
  updates [check|install] show, look for or install system updates
  startup [set <id> on|off]
                          list or switch apps that start with the session
  procs [watch <ms>|end <pid>...]
                          stream processes as JSON lines, or end processes";

fn mode(arg: Option<&String>, current: Mode) -> Result<Mode, String> {
    match arg {
        None => Ok(current),
        Some(text) => Mode::parse(text).ok_or_else(|| format!("unknown mode: {text}")),
    }
}

fn paint(paths: &Paths, state: &mut State) -> Result<(), String> {
    std::fs::create_dir_all(&paths.state).map_err(|e| e.to_string())?;
    if let Ok(entries) = std::fs::read_dir(&paths.state) {
        for entry in entries.flatten() {
            let name = entry.file_name();
            let name = name.to_string_lossy();
            if name.starts_with("gradient") && name.ends_with(".png") {
                let _ = std::fs::remove_file(entry.path());
            }
        }
    }
    let tag = state.seed.rgb().hex().trim_start_matches('#').to_string();
    let file = paths
        .state
        .join(format!("gradient-{tag}-{}.png", state.mode.name()));
    gradient::write(state.seed, state.mode, &file)?;
    state.wallpaper = file.to_string_lossy().into_owned();
    state.apply(paths)?;
    state.show_wallpaper()
}

fn painted(paths: &Paths, state: &State) -> bool {
    let path = std::path::Path::new(&state.wallpaper);
    path.parent() == Some(paths.state.as_path())
        && path
            .file_name()
            .is_some_and(|n| n.to_string_lossy().starts_with("gradient"))
}

fn helper(args: &[String]) -> Option<Result<(), String>> {
    let arg = |i: usize| args.get(i).map(String::as_str).unwrap_or("");
    let rest = |i: usize| args.get(i..).unwrap_or(&[]);
    let failed = |message: String| {
        if message.is_empty() {
            Ok(())
        } else {
            Err(message)
        }
    };
    Some(match arg(0) {
        "brightness" => brightness::run(rest(1)),
        "clip" => clip::run(rest(1)),
        "jump" => jump::run(arg(1)),
        "net" => net::run(rest(1)),
        "fonts" => fonts::run(),
        "open" => open::run(&rest(1).join(" ")),
        "storage" => storage::run(rest(1)),
        "printers" => printers::run(rest(1)),
        "about" => about::run(),
        "thumbs" => thumbs::run(rest(1)),
        "progress" => progress::run(),
        "sensors" => {
            probe::sensors();
            Ok(())
        }
        "top" => {
            probe::top(arg(1));
            Ok(())
        }
        "recent" => {
            probe::recent(std::path::Path::new(
                &std::env::var("HOME").unwrap_or_default(),
            ));
            Ok(())
        }
        "run" => failed(launch::run(arg(1), rest(2))),
        "focus" => failed(launch::focus(arg(1), rest(2))),
        "term" => failed(launch::term(rest(1))),
        "reveal" => failed(launch::reveal(arg(1))),
        "remove" => failed(launch::uninstall(arg(1))),
        "locate" => failed(launch::locate(arg(1))),
        "snap" => snap::run(rest(1)),
        "windows" => windows::run(arg(1) == "--stream"),
        "window" => windows::control(rest(1)),
        "desktop" => windows::desktop(rest(1)),
        "raise" => windows::raise(rest(1)),
        "procs" => procs::run(rest(1)),
        "files" => files::run(rest(1)),
        "clock" => clock::run(rest(1)),
        "airplane" => airplane::run(rest(1)),
        "privacy" => privacy::run(),
        "services" => services::run(rest(1)),
        _ => return None,
    })
}

fn execute(args: &[String]) -> Result<(), String> {
    if let Some(result) = helper(args) {
        return result;
    }
    let paths = Paths::detect()?;
    let action = args.first().map(String::as_str);
    if action == Some("terminal") {
        return session::terminal(&paths, args.get(1).map_or("", String::as_str));
    }
    let _guard = match action {
        Some("style") if args.len() == 1 => None,
        Some(
            "install" | "wall" | "restore" | "color" | "pick" | "gradient" | "mode" | "style"
            | "sddm",
        ) => Some(session::writer(&paths)?),
        _ => None,
    };
    let mut state = State::load(&paths);
    match args.first().map(String::as_str) {
        Some("uninstall") => install::remove(&paths),
        Some("outputs") => outputs::run(&paths, &args[1..]),
        Some("defaults") => defaults::run(&paths.config, &args[1..]),
        Some("startup") => startup::run(&paths.config, &args[1..]),
        Some("layouts") => layouts::run(&paths, &args[1..]),
        Some("account") => account::run(&paths.home, &args[1..]),
        Some("pointer") => pointer::run(&paths, &args[1..]),
        Some("cursors") => cursors::run(&paths),
        Some("mouse") => mouse::run(&paths, &args[1..]),
        Some("updates") => updates::run(&paths, &args[1..]),
        Some("install") => {
            install::run(&paths)?;
            if state.wallpaper.is_empty()
                && let Err(e) = paint(&paths, &mut state)
            {
                println!("note    {e}; the wallpaper appears with the next sway session");
            }
            Ok(())
        }
        Some("wall") => {
            let arg = args.get(1).ok_or(USAGE)?;
            let image = if ["next", "prev", "random"].contains(&arg.as_str()) {
                let settings = std::fs::read_to_string(paths.config.join("igris/settings.json"))
                    .unwrap_or_default();
                let env = std::env::var("IGRIS_WALLPAPERS").ok();
                let dir = wallpaper::folder(&settings, env.as_deref(), &paths.home);
                wallpaper::pick(&wallpaper::list(&dir), &state.wallpaper, arg)
                    .ok_or_else(|| format!("no images in {}", dir.display()))?
            } else {
                paths.expand(arg)
            };
            let image = image
                .canonicalize()
                .map_err(|e| format!("{}: {e}", image.display()))?;
            state.seed = palette::extract(&image)?;
            state.mode = mode(args.get(2), state.mode)?;
            state.wallpaper = image.to_string_lossy().into_owned();
            state.apply(&paths)?;
            state.show_wallpaper()
        }
        Some("restore") => {
            session::login(&paths)?;
            state.refresh(&paths)?;
            if state.style == style::Style::Terminal {
                return session::start(&paths);
            }
            let missing =
                state.wallpaper.is_empty() || !std::path::Path::new(&state.wallpaper).is_file();
            if missing || !paths.state.join("scheme.json").is_file() {
                return paint(&paths, &mut state);
            }
            state.show_wallpaper()
        }
        Some("color") => {
            let text = args.get(1).ok_or(USAGE)?;
            let rgb = Rgb::parse(text).ok_or_else(|| format!("not a hex color: {text}"))?;
            state.seed = Oklch::from_lab(color::oklab(rgb));
            state.mode = mode(args.get(2), state.mode)?;
            if painted(&paths, &state) {
                return paint(&paths, &mut state);
            }
            state.apply(&paths)
        }
        Some("pick") => {
            let rgb = pick::run()?;
            println!("{}", rgb.hex());
            if args.get(1).map(String::as_str) == Some("theme") {
                state.seed = Oklch::from_lab(color::oklab(rgb));
                return state.apply(&paths);
            }
            Ok(())
        }
        Some("gradient") => {
            state.mode = mode(args.get(1), state.mode)?;
            paint(&paths, &mut state)
        }
        Some("mode") => {
            state.mode = match args.get(1) {
                Some(_) => mode(args.get(1), state.mode)?,
                None => state.mode.flip(),
            };
            if painted(&paths, &state) {
                return paint(&paths, &mut state);
            }
            state.apply(&paths)
        }
        Some("style") => match args.get(1) {
            None => {
                println!("{}", state.style.name());
                Ok(())
            }
            Some(name) => session::change(&paths, state, name),
        },
        Some("doctor") => doctor::run(&paths.root),
        Some("sddm") => {
            state.apply(&paths)?;
            sddm::stage(&paths, &state)
        }
        Some("scheme") => {
            println!("{}", paths.state.join("scheme.json").display());
            Ok(())
        }
        _ => Err(USAGE.into()),
    }
}

fn main() -> ExitCode {
    let args: Vec<String> = std::env::args().skip(1).collect();
    let arg = |i: usize| args.get(i).map(String::as_str).unwrap_or("");
    match arg(0) {
        "shot" => return capture::shot(arg(1), arg(2), arg(3)),
        "record" => return capture::record(arg(1), arg(2), arg(3)),
        _ => {}
    }
    match execute(&args) {
        Ok(()) => ExitCode::SUCCESS,
        Err(message) => {
            eprintln!("{message}");
            ExitCode::FAILURE
        }
    }
}
