use std::path::Path;
use std::process::Command;

const DEFAULTS: [(&str, &str); 14] = [
    ("inode/directory", "thunar.desktop"),
    ("image/png", "imv.desktop"),
    ("image/jpeg", "imv.desktop"),
    ("image/webp", "imv.desktop"),
    ("image/gif", "imv.desktop"),
    ("video/mp4", "mpv.desktop"),
    ("video/webm", "mpv.desktop"),
    ("video/x-matroska", "mpv.desktop"),
    ("audio/mpeg", "mpv.desktop"),
    ("audio/flac", "mpv.desktop"),
    ("text/plain", "org.neovim.nvim.desktop"),
    ("application/pdf", "brave-browser.desktop"),
    ("x-scheme-handler/http", "brave-browser.desktop"),
    ("x-scheme-handler/https", "brave-browser.desktop"),
];

fn installed(desktop: &str) -> bool {
    ["/usr/share/applications", "/usr/local/share/applications"]
        .iter()
        .any(|dir| Path::new(dir).join(desktop).is_file())
}

fn chosen(list: &str, mime: &str) -> bool {
    let mut section = false;
    for line in list.lines() {
        let line = line.trim();
        if line.starts_with('[') {
            section = line == "[Default Applications]";
        } else if section && line.split('=').next() == Some(mime) {
            return true;
        }
    }
    false
}

pub fn fill(config: &Path) {
    let list = std::fs::read_to_string(config.join("mimeapps.list")).unwrap_or_default();
    for (mime, desktop) in DEFAULTS {
        if chosen(&list, mime) || !installed(desktop) {
            continue;
        }
        let ok = Command::new("xdg-mime")
            .args(["default", desktop, mime])
            .status()
            .is_ok_and(|s| s.success());
        if ok {
            println!("open    {mime} with {desktop}");
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn respects_existing_choices() {
        let list = "[Added Associations]\nimage/png=a.desktop\n\n[Default Applications]\ntext/plain=b.desktop\n";
        assert!(chosen(list, "text/plain"));
        assert!(!chosen(list, "image/png"));
        assert!(!chosen("", "text/plain"));
    }
}
