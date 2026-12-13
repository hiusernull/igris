use std::fs;
use std::path::Path;

const MARK: &str = "X-Igris-Hidden=true";

pub const ENTRIES: [&str; 14] = [
    "xfce4-about.desktop",
    "foot-server.desktop",
    "footclient.desktop",
    "thunar-bulk-rename.desktop",
    "thunar-settings.desktop",
    "jconsole-java-openjdk.desktop",
    "jshell-java-openjdk.desktop",
    "lstopo.desktop",
    "qv4l2.desktop",
    "qvidcap.desktop",
    "xgps.desktop",
    "xgpsspeed.desktop",
    "cups.desktop",
    "vim.desktop",
];

pub fn stub(name: &str) -> String {
    format!("[Desktop Entry]\nType=Application\nName={name}\nNoDisplay=true\n{MARK}\n")
}

pub fn ours(text: &str) -> bool {
    text.lines().any(|l| l.trim() == MARK)
}

pub fn apply(dir: &Path) {
    if fs::create_dir_all(dir).is_err() {
        return;
    }
    for name in ENTRIES {
        let target = dir.join(name);
        if target.exists() || !Path::new("/usr/share/applications").join(name).exists() {
            continue;
        }
        if fs::write(&target, stub(name.trim_end_matches(".desktop"))).is_ok() {
            println!("hide    {name}");
        }
    }
}

pub fn remove(dir: &Path) {
    for name in ENTRIES {
        let target = dir.join(name);
        if fs::read_to_string(&target).is_ok_and(|t| ours(&t)) && fs::remove_file(&target).is_ok() {
            println!("show    {name}");
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_our_stubs_are_removed() {
        assert!(ours(&stub("vim")));
        assert!(!ours("[Desktop Entry]\nName=vim\nNoDisplay=true\n"));
    }
}
