use std::env;
use std::path::Path;
use std::process::Command;

const TOOLS: [(&str, &str, bool); 22] = [
    ("sway", "compositor", true),
    ("qs", "quickshell, the shell runtime", true),
    ("swaybg", "wallpaper", true),
    ("swaylock", "terminal session lock", false),
    ("foot", "terminal", false),
    ("nvim", "editor", false),
    ("brightnessctl", "brightness keys and slider", false),
    ("ddcutil", "external monitor brightness with DDC/CI", false),
    ("grim", "screenshots", false),
    ("slurp", "region selection", false),
    ("wl-copy", "clipboard writes", false),
    ("cliphist", "clipboard history", false),
    ("swappy", "screenshot editing", false),
    ("notify-send", "shell notifications from scripts", false),
    ("wlsunset", "night light", false),
    ("wf-recorder", "screen recording", false),
    ("fastfetch", "system summary", false),
    ("gsettings", "GTK dark mode", false),
    (
        "/usr/lib/xdg-desktop-portal-wlr",
        "screen sharing portal",
        false,
    ),
    ("qt6ct", "Qt application themes", false),
    (
        "/usr/lib/xdg-desktop-portal-gtk",
        "desktop settings and file dialogs",
        false,
    ),
    ("pcmanfm-qt", "file manager", false),
];

const FONTS: [&str; 4] = [
    "Inter",
    "JetBrains Mono",
    "Material Symbols Rounded",
    "Noto Color Emoji",
];

fn found(name: &str) -> bool {
    if name.starts_with('/') {
        return Path::new(name).is_file();
    }
    env::var_os("PATH")
        .is_some_and(|path| env::split_paths(&path).any(|dir| dir.join(name).is_file()))
}

fn font(family: &str) -> bool {
    Command::new("fc-list")
        .arg(family)
        .output()
        .is_ok_and(|out| !out.stdout.is_empty())
}

pub fn run(root: &Path) -> Result<(), String> {
    let mut missing = 0;
    for (tool, purpose, needed) in TOOLS {
        let ok = found(tool);
        if !ok && needed {
            missing += 1;
        }
        let mark = if ok {
            "ok  "
        } else if needed {
            "FAIL"
        } else {
            "miss"
        };
        println!("{mark}  {tool:<24} {purpose}");
    }
    for family in FONTS {
        let ok = font(family);
        println!("{}  {family:<24} font", if ok { "ok  " } else { "miss" });
    }
    let icons = Path::new("/usr/share/icons/Papirus-Dark").is_dir();
    println!(
        "{}  {:<24} icon theme",
        if icons { "ok  " } else { "miss" },
        "Papirus"
    );
    let shader = root.join("shell/shaders/frost.frag.qsb").is_file();
    println!(
        "{}  {:<24} lock screen blur, run igris install",
        if shader { "ok  " } else { "miss" },
        "frost.qsb"
    );
    if missing > 0 {
        return Err(format!("{missing} required tool(s) missing"));
    }
    Ok(())
}
