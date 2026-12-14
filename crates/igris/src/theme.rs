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

fn write(path: &Path, text: &str) -> Result<(), String> {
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

    pub fn apply(&self, paths: &Paths) -> Result<(), String> {
        fs::create_dir_all(&paths.generated)
            .map_err(|e| format!("cannot create {}: {e}", paths.generated.display()))?;
        let colors = palette::build(self.seed, self.mode);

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
                text.push('\n');
                text.push_str(&extra);
            }
            write(&paths.generated.join(name), &render::fill(&text, &vars))?;
        }

        crate::outputs::ensure(paths);
        crate::layouts::ensure(paths);
        crate::pointer::ensure(paths, matches!(self.style, Style::Windows | Style::Xp));
        crate::mouse::ensure(paths);
        let keys = paths.root.join("config/sway/keys");
        let profile = fs::read_to_string(keys.join(self.style.name()))
            .or_else(|_| fs::read_to_string(keys.join("default")))
            .unwrap_or_default();
        let before = fs::read_to_string(paths.generated.join("keys")).ok();
        write(&paths.generated.join("keys"), &profile)?;
        let rebind = before.is_some_and(|b| b != profile);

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
        if rebind {
            let _ = sway::run("reload");
        }
        let gaps = self.style.gaps();
        let _ = sway::run(&format!(
            "gaps inner all set {gaps}; gaps outer all set {}",
            gaps / 3
        ));
        if sway::fx() {
            let _ = sway::run(&format!(
                "corner_radius {}; shadow_blur_radius {}",
                self.style.radius(),
                self.style.shadow()
            ));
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

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

    #[test]
    fn xp_templates_render_without_unresolved_tokens() {
        let root = PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("..")
            .join("..");
        let templates = root.join("templates");
        for mode in [Mode::Light, Mode::Dark] {
            let colors = palette::build(palette::FALLBACK, mode);
            let mut vars = HashMap::new();
            vars.insert("mode".to_string(), mode.name().to_string());
            vars.insert("icons".to_string(), "Papirus-Light".to_string());
            vars.insert("wallpaper".to_string(), String::new());
            vars.insert("style".to_string(), Style::Xp.name().to_string());
            vars.insert("radius".to_string(), Style::Xp.radius().to_string());
            vars.insert("control".to_string(), Style::Xp.control().to_string());
            vars.insert("gaps".to_string(), Style::Xp.gaps().to_string());
            vars.insert("pad".to_string(), (Style::Xp.gaps() * 2).to_string());
            vars.insert("font".to_string(), Style::Xp.font().to_string());
            vars.insert("spread".to_string(), Style::Xp.shadow().to_string());
            vars.insert("config".to_string(), "/tmp/igris-test/config".to_string());
            vars.insert(
                "generated".to_string(),
                "/tmp/igris-test/generated".to_string(),
            );
            for (name, rgb) in &colors {
                let hex = rgb.hex();
                vars.insert(format!("{name}.strip"), hex[1..].to_string());
                vars.insert(
                    format!("{name}.rgb"),
                    format!("{}, {}, {}", rgb.0, rgb.1, rgb.2),
                );
                vars.insert(name.clone(), hex);
            }
            for entry in fs::read_dir(&templates).unwrap().flatten() {
                let path = entry.path();
                if !path.is_file() {
                    continue;
                }
                let name = path.file_name().unwrap();
                let mut text = fs::read_to_string(&path).unwrap();
                if let Ok(extra) = fs::read_to_string(templates.join("xp").join(name)) {
                    text.push('\n');
                    text.push_str(&extra);
                }
                let rendered = render::fill(&text, &vars);
                assert!(
                    !rendered.contains("{{"),
                    "unresolved placeholder in {:?}: {}",
                    name,
                    rendered
                );
            }
        }
        assert!(root.join("config/sway/keys/xp").is_file());
        assert!(templates.join("xp/sway").is_file());
        assert!(templates.join("xp/gtk.css").is_file());
        assert!(templates.join("xp/qt.qss").is_file());
    }
}
