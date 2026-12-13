use crate::paths::Paths;
use crate::theme::State;
use image::imageops::FilterType;
use std::fs;

const FILES: [&str; 3] = ["Main.qml", "Fluent.qml", "metadata.desktop"];

pub fn stage(paths: &Paths, state: &State) -> Result<(), String> {
    let out = paths.state.join("sddm");
    let _ = fs::remove_dir_all(&out);
    fs::create_dir_all(&out).map_err(|e| format!("cannot create {}: {e}", out.display()))?;
    for name in FILES {
        fs::copy(paths.root.join("sddm").join(name), out.join(name))
            .map_err(|e| format!("cannot copy {name}: {e}"))?;
    }
    let font = paths
        .root
        .join("shell/assets/fonts/FluentSystemIcons-Regular.ttf");
    fs::copy(&font, out.join("FluentSystemIcons-Regular.ttf"))
        .map_err(|e| format!("cannot copy the icon font: {e}"))?;
    let conf = paths.generated.join("sddm.conf");
    let conf = if conf.is_file() {
        conf
    } else {
        paths.root.join("sddm/theme.conf")
    };
    fs::copy(&conf, out.join("theme.conf")).map_err(|e| format!("cannot copy theme.conf: {e}"))?;
    if !state.wallpaper.is_empty() {
        let image = image::open(&state.wallpaper)
            .map_err(|e| format!("cannot read {}: {e}", state.wallpaper))?;
        let image = if image.width() > 2560 {
            image.resize(2560, 2560, FilterType::Triangle)
        } else {
            image
        };
        image
            .to_rgb8()
            .save(out.join("background.jpg"))
            .map_err(|e| format!("cannot write background: {e}"))?;
    }
    println!("staged  {}", out.display());
    println!();
    println!("install it as the login screen with:");
    println!("  sudo rm -rf /usr/share/sddm/themes/igris");
    println!(
        "  sudo cp -r {} /usr/share/sddm/themes/igris",
        out.display()
    );
    println!("  sudo mkdir -p /etc/sddm.conf.d");
    println!("  printf '[Theme]\\nCurrent=igris\\n' | sudo tee /etc/sddm.conf.d/igris.conf");
    println!();
    println!(
        "preview: sddm-greeter-qt6 --test-mode --theme {}",
        out.display()
    );
    Ok(())
}
