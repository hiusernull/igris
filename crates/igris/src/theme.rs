use crate::color::Oklch;
use crate::palette::{self, Mode};
use crate::paths::Paths;
use crate::render;
use crate::style::Style;
use crate::sway;
use std::collections::HashMap;
use std::fs;
use std::path::Path;
use std::process::{Command, Stdio};

pub struct State {
    pub seed: Oklch,
    pub mode: Mode,
    pub style: Style,
    pub wallpaper: String,
}

fn read(path: &Path) -> Option<String> {
    fs::read_to_string(path).ok().map(|s| s.trim().to_string())
}

pub(crate) fn write(path: &Path, text: &str) -> Result<(), String> {
    let temp = path.with_extension("tmp");
    fs::write(&temp, text).map_err(|e| format!("cannot write {}: {e}", temp.display()))?;
    fs::rename(&temp, path).map_err(|e| format!("cannot write {}: {e}", path.display()))
}

fn quote(text: &str) -> String {
    let mut out = String::with_capacity(text.len() + 2);
    out.push('"');
    for ch in text.chars() {
        match ch {
            '"' => out.push_str("\\\""),
            '\\' => out.push_str("\\\\"),
            c if (c as u32) < 0x20 => out.push_str(&format!("\\u{:04x}", c as u32)),
            c => out.push(c),
        }
    }
    out.push('"');
    out
}

impl State {
    pub fn load(paths: &Paths) -> Self {
        let seed = read(&paths.state.join("seed"))
            .and_then(|text| {
                let parts: Vec<f32> = text
                    .split_whitespace()
                    .filter_map(|v| v.parse().ok())
                    .collect();
                (parts.len() == 3).then(|| Oklch::new(parts[0], parts[1], parts[2]))
            })
            .unwrap_or(palette::FALLBACK);
        let mode = read(&paths.state.join("mode"))
            .and_then(|m| Mode::parse(&m))
            .unwrap_or(Mode::Dark);
        let wallpaper = read(&paths.state.join("wallpaper")).unwrap_or_default();
        let style = read(&paths.state.join("style"))
            .and_then(|s| Style::parse(&s))
            .unwrap_or(Style::Windows);
        Self {
            seed,
            mode,
            style,
            wallpaper,
        }
    }

    pub fn show_wallpaper(&self) -> Result<(), String> {
        if self.style == Style::Terminal {
            return Ok(());
        }
        crate::wallpaper::show(&self.wallpaper)
    }

    fn bindings(&self, paths: &Paths) -> Result<String, String> {
        let keys = paths.root.join("config/sway/keys");
        let mut profile = String::new();
        if self.style != Style::Terminal {
            profile = fs::read_to_string(keys.join("graphical"))
                .map_err(|e| format!("cannot read graphical bindings: {e}"))?;
            profile.push('\n');
        }
        profile.push_str(
            &fs::read_to_string(keys.join(self.style.name()))
                .map_err(|e| format!("cannot read {} bindings: {e}", self.style.name()))?,
        );
        Ok(profile)
    }

    fn effects(&self) -> bool {
        !matches!(self.style, Style::Classic | Style::Terminal) && sway::fx()
    }

    pub fn refresh(&self, paths: &Paths) -> Result<(), String> {
        let stale = fs::read_to_string(paths.generated.join("keys"))
            .ok()
            .as_ref()
            != Some(&self.bindings(paths)?);
        if stale || self.effects_changed(paths, self.effects()) {
            self.apply(paths)?;
        }
        Ok(())
    }

    fn effects_changed(&self, paths: &Paths, enabled: bool) -> bool {
        !fs::read_to_string(paths.generated.join("sway"))
            .is_ok_and(|text| text.contains("corner_radius ") == enabled)
    }

    pub fn apply(&self, paths: &Paths) -> Result<(), String> {
        let profile = self.bindings(paths)?;
        let effects = self.effects();
        let changed = self.effects_changed(paths, effects);
        fs::create_dir_all(&paths.generated)
            .map_err(|e| format!("cannot create {}: {e}", paths.generated.display()))?;
        let colors = palette::desktop(self.seed, self.mode, self.style);

        let mut vars = HashMap::new();
        vars.insert("mode".to_string(), self.mode.name().to_string());
        vars.insert(
            "icons".to_string(),
            if self.mode == Mode::Dark {
                "Papirus-Dark"
            } else {
                "Papirus-Light"
            }
            .to_string(),
        );
        vars.insert("wallpaper".to_string(), self.wallpaper.clone());
        vars.insert("style".to_string(), self.style.name().to_string());
        vars.insert("radius".to_string(), self.style.radius().to_string());
        vars.insert("control".to_string(), self.style.control().to_string());
        vars.insert("gaps".to_string(), self.style.gaps().to_string());
        vars.insert("pad".to_string(), (self.style.gaps() * 2).to_string());
        vars.insert("font".to_string(), self.style.font().to_string());
        vars.insert("spread".to_string(), self.style.shadow().to_string());
        vars.insert("config".to_string(), paths.config.display().to_string());
        vars.insert(
            "generated".to_string(),
            paths.generated.display().to_string(),
        );
        let mut json = Vec::with_capacity(colors.len());
        for (name, rgb) in &colors {
            let hex = rgb.hex();
            json.push(format!("    {}: {}", quote(name), quote(&hex)));
            vars.insert(format!("{name}.strip"), hex[1..].to_string());
            vars.insert(
                format!("{name}.rgb"),
                format!("{}, {}, {}", rgb.0, rgb.1, rgb.2),
            );
            vars.insert(name.clone(), hex);
        }

        let templates = paths.root.join("templates");
        let entries = fs::read_dir(&templates)
            .map_err(|e| format!("cannot read {}: {e}", templates.display()))?;
        for entry in entries.flatten() {
            let path = entry.path();
            if !path.is_file() {
                continue;
            }
            let Some(name) = path.file_name() else {
                continue;
            };
            let mut text = fs::read_to_string(&path)
                .map_err(|e| format!("cannot read {}: {e}", path.display()))?;
            if let Ok(extra) = fs::read_to_string(templates.join(self.style.name()).join(name)) {
                if (self.style == Style::Classic && name == "sway")
                    || (self.style == Style::Terminal && name == "foot.ini")
                {
                    text.clear();
                }
                text.push('\n');
                text.push_str(&extra);
            }
            if name == "sway" && effects {
                let folder = templates.join("effects");
                for layer in ["common", self.style.name()] {
                    if let Ok(extra) = fs::read_to_string(folder.join(layer)) {
                        text.push('\n');
                        text.push_str(&extra);
                    }
                }
            }
            write(&paths.generated.join(name), &render::fill(&text, &vars))?;
        }

        crate::outputs::ensure(paths);
        crate::layouts::ensure(paths);
        crate::pointer::ensure(
            paths,
            matches!(self.style, Style::Windows | Style::Xp | Style::Classic),
        );
        crate::mouse::ensure(paths);
        let before = fs::read_to_string(paths.generated.join("keys")).ok();
        write(&paths.generated.join("keys"), &profile)?;
        let rebind = changed || before.as_deref() != Some(&profile);

        let scheme = format!(
            "{{\n  \"mode\": {},\n  \"style\": {},\n  \"wallpaper\": {},\n  \"colors\": {{\n{}\n  }}\n}}\n",
            quote(self.mode.name()),
            quote(self.style.name()),
            quote(&self.wallpaper),
            json.join(",\n")
        );
        write(&paths.state.join("scheme.json"), &scheme)?;
        write(
            &paths.state.join("seed"),
            &format!("{} {} {}", self.seed.l, self.seed.c, self.seed.h),
        )?;
        write(&paths.state.join("mode"), self.mode.name())?;
        write(&paths.state.join("style"), self.style.name())?;
        write(&paths.state.join("wallpaper"), &self.wallpaper)?;

        if let Ok(text) = fs::read_to_string(paths.generated.join("sway")) {
            let commands: Vec<&str> = text
                .lines()
                .map(str::trim)
                .filter(|l| l.starts_with("client."))
                .collect();
            if !commands.is_empty() {
                let _ = sway::run(&commands.join("; "));
            }
        }
        if rebind && std::env::var_os("SWAYSOCK").is_some() {
            let reply = sway::run("reload")?;
            if !matches!(crate::json::parse(&reply), Some(crate::json::Value::Arr(items)) if !items.is_empty() && items.iter().all(|item| item.flag("success")))
            {
                return Err(format!("sway rejected the profile: {reply}"));
            }
        }
        let gaps = self.style.gaps();
        let _ = sway::run(&format!(
            "gaps inner all set {gaps}; gaps outer all set {}",
            gaps / 3
        ));
        if effects {
            let _ = sway::run(&format!(
                "corner_radius {}; shadow_blur_radius {}",
                self.style.radius(),
                self.style.shadow()
            ));
        }
        if self.style == Style::Terminal {
            return Ok(());
        }
        let dark = self.mode == Mode::Dark;
        quiet("pkill", &["-USR1", "-x", "nvim"]);
        quiet(
            "gsettings",
            &[
                "set",
                "org.gnome.desktop.interface",
                "color-scheme",
                if dark { "prefer-dark" } else { "prefer-light" },
            ],
        );
        quiet(
            "gsettings",
            &[
                "set",
                "org.gnome.desktop.interface",
                "gtk-theme",
                match (
                    dark,
                    std::path::Path::new("/usr/share/themes/adw-gtk3").is_dir(),
                ) {
                    (true, true) => "adw-gtk3-dark",
                    (false, true) => "adw-gtk3",
                    (true, false) => "Adwaita-dark",
                    (false, false) => "Adwaita",
                },
            ],
        );
        quiet(
            "gsettings",
            &[
                "set",
                "org.gnome.desktop.wm.preferences",
                "button-layout",
                self.style.buttons(),
            ],
        );
        quiet(
            "gsettings",
            &[
                "set",
                "org.gnome.desktop.interface",
                "font-name",
                &format!("{} 10", self.style.font()),
            ],
        );
        let icons = if dark {
            "Papirus-Dark"
        } else {
            "Papirus-Light"
        };
        if std::path::Path::new("/usr/share/icons")
            .join(icons)
            .is_dir()
        {
            quiet(
                "gsettings",
                &["set", "org.gnome.desktop.interface", "icon-theme", icons],
            );
        }
        Ok(())
    }
}

pub fn quiet(program: &str, args: &[&str]) {
    let _ = Command::new(program)
        .args(args)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .status();
}
