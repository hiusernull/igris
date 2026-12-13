mod color;
mod install;
mod palette;
mod paths;
mod render;
mod sway;
mod theme;
mod wallpaper;

use color::{Oklch, Rgb};
use palette::Mode;
use paths::Paths;
use std::process::ExitCode;
use theme::State;

const USAGE: &str = "usage: igris <command>

commands:
  install                 link configs, build shaders, write the first theme
  wall <image> [mode]     set wallpaper and derive the theme from it
  wall next|prev|random   step through the wallpaper folder
  color <hex> [mode]      derive the theme from a single color
  mode [dark|light]       switch or toggle the theme mode
  restore                 show the saved wallpaper, used at login
  scheme                  print the current scheme path";

fn mode(arg: Option<&String>, current: Mode) -> Result<Mode, String> {
    match arg {
        None => Ok(current),
        Some(text) => Mode::parse(text).ok_or_else(|| format!("unknown mode: {text}")),
    }
}

fn execute(args: &[String]) -> Result<(), String> {
    let paths = Paths::detect()?;
    let mut state = State::load(&paths);
    match args.first().map(String::as_str) {
        Some("install") => install::run(&paths),
        Some("wall") => {
            let arg = args.get(1).ok_or(USAGE)?;
            let image = if ["next", "prev", "random"].contains(&arg.as_str()) {
                let settings = std::fs::read_to_string(paths.config.join("igris/settings.json"))
                    .unwrap_or_default();
                let dir = wallpaper::folder(&settings, &paths.home);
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
            wallpaper::show(&state.wallpaper)
        }
        Some("restore") => {
            let _ = std::fs::remove_file(paths.state.join("locked"));
            wallpaper::show(&state.wallpaper)
        }
        Some("color") => {
            let text = args.get(1).ok_or(USAGE)?;
            let rgb = Rgb::parse(text).ok_or_else(|| format!("not a hex color: {text}"))?;
            state.seed = Oklch::from_lab(color::oklab(rgb));
            state.mode = mode(args.get(2), state.mode)?;
            state.apply(&paths)
        }
        Some("mode") => {
            state.mode = match args.get(1) {
                Some(_) => mode(args.get(1), state.mode)?,
                None => state.mode.flip(),
            };
            state.apply(&paths)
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
    match execute(&args) {
        Ok(()) => ExitCode::SUCCESS,
        Err(message) => {
            eprintln!("{message}");
            ExitCode::FAILURE
        }
    }
}
