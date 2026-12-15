use crate::{paths::Paths, style::Style, theme};
use std::fs;
use std::path::Path;

fn save(path: &Path, text: &str) -> Result<(), String> {
    if fs::read_to_string(path).as_deref().ok() == Some(text) {
        return Ok(());
    }
    theme::write(path, text)
}

fn asset(paths: &Paths, source: &str) -> Result<String, String> {
    fs::read_to_string(paths.root.join(source)).map_err(|e| format!("cannot read {source}: {e}"))
}

const MARKS: &[(&str, &str)] = &[
    ("user-home", "M2 11 12 3l10 8M5 9v12h5v-7h4v7h5V9"),
    ("user-desktop", "M2 4h20v13H2zM12 17v4m-5 0h10"),
    ("folder-download", "M12 2v13m-6-6 6 6 6-6M3 16v5h18v-5"),
    (
        "folder-documents",
        "M5 2h9l5 5v15H5zM14 2v6h5M9 12h6m-6 5h6",
    ),
    (
        "folder-music",
        "M9 17V6l11-3v12M9 17a3 3 0 1 1-6 0 3 3 0 0 1 6 0m11-2a3 3 0 1 1-6 0 3 3 0 0 1 6 0",
    ),
    (
        "folder-pictures",
        "M2 4h20v16H2zM3 17l6-6 5 5 3-3 5 5M16 8h1",
    ),
    ("folder-videos", "M2 5h13v14H2zM15 10l7-4v12l-7-4"),
    (
        "folder-publicshare",
        "M9 8a4 4 0 1 1 8 0 4 4 0 0 1-8 0M5 21a8 7 0 0 1 16 0",
    ),
    ("folder-templates", "M3 3h18v18H3zM3 9h18M10 9v12"),
    ("folder-remote", "M5 4h14v9H5zM12 13v5M3 21v-3h18v3"),
];

const ACTIONS: &[(&str, &str)] = &[
    ("go-previous", "M20 12H4m7-7-7 7 7 7"),
    ("go-next", "M4 12h16m-7-7 7 7-7 7"),
    ("go-up", "M12 20V4m-7 7 7-7 7 7"),
    ("go-home", "M2 11 12 3l10 8M5 9v12h5v-7h4v7h5V9"),
    ("view-refresh", "M20 10a8 8 0 1 0-1 7M20 4v6h-6"),
    (
        "edit-find",
        "M16 10a6.5 6.5 0 1 1-13 0 6.5 6.5 0 0 1 13 0M14 15l7 7",
    ),
    (
        "view-list-icons",
        "M4 4h6v6H4zm10 0h6v6h-6zM4 14h6v6H4zm10 0h6v6h-6z",
    ),
    (
        "view-list-details",
        "M4 5h1m5 0h10M4 12h1m5 0h10M4 19h1m5 0h10",
    ),
];

pub fn generate(paths: &Paths, style: Style, dark: bool) -> Result<String, String> {
    let fallback = if dark {
        "Papirus-Dark"
    } else {
        "Papirus-Light"
    };
    let (source, transform, ink) = match style {
        Style::Windows => (
            "shell/assets/windows/directory.svg",
            "translate(10 13) scale(.56)",
            "#194682",
        ),
        Style::Classic => (
            "shell/modules/classic/art/folder.svg",
            "translate(10 13) scale(.53)",
            "#4c3100",
        ),
        Style::Xp => (
            "shell/modules/luna/folder.svg",
            "translate(13 13) scale(.55)",
            "#774100",
        ),
        Style::Macos => ("templates/icons/macos.svg", "translate(20 26)", "#146ba8"),
        Style::Kde => ("templates/icons/kde.svg", "translate(20 25)", "#12476c"),
        Style::Hyprland => (
            "templates/icons/hyprland.svg",
            "translate(20 26)",
            "#84eadf",
        ),
        Style::Gnome => return Ok("Adwaita".into()),
        Style::Terminal => return Ok(fallback.into()),
    };
    let name = format!(
        "Igris-{}-{}",
        style.name(),
        if dark { "dark" } else { "light" }
    );
    let dir = paths.data().join("icons").join(&name);
    let scalable = dir.join("scalable");
    fs::create_dir_all(&scalable).map_err(|e| format!("cannot create {name}: {e}"))?;
    let folder = asset(paths, source)?;
    let icon = |id: &str, svg: &str| save(&scalable.join(format!("{id}.svg")), svg);
    for id in [
        "folder",
        "inode-directory",
        "folder-open",
        "folder-drag-accept",
        "gtk-directory",
    ] {
        icon(id, &folder)?;
    }
    for (id, d) in MARKS {
        if *id == "user-home" && matches!(style, Style::Windows | Style::Classic)
            || *id == "user-desktop" && style == Style::Classic
        {
            continue;
        }
        let mark = format!(
            r#"<path transform="{transform}" d="{d}" fill="none" stroke="{ink}" stroke-width="2.2" stroke-linejoin="round" stroke-linecap="round"/></svg>"#
        );
        icon(id, &folder.replace("</svg>", &mark))?;
    }
    let (tone, weight, cap) = match style {
        Style::Classic => ("#121212", 2.5, "square"),
        Style::Xp => ("#2878bb", 2.4, "round"),
        Style::Macos => (if dark { "#dfdfe4" } else { "#505057" }, 2.0, "round"),
        Style::Hyprland => (if dark { "#80e5d4" } else { "#136e68" }, 1.8, "round"),
        _ => (if dark { "#f2f2f2" } else { "#252525" }, 1.6, "round"),
    };
    for (id, d) in ACTIONS {
        let svg = format!(
            r#"<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24"><path d="{d}" fill="none" stroke="{tone}" stroke-width="{weight}" stroke-linecap="{cap}" stroke-linejoin="round"/></svg>"#
        );
        icon(id, &svg)?;
    }
    let assets: &[(&str, &str)] = match style {
        Style::Windows => &[
            ("pcmanfm-qt", "assets/windows/folder"),
            ("user-home", "assets/windows/home"),
            ("computer", "assets/windows/computer"),
            ("network-workgroup", "assets/windows/network"),
            ("user-trash", "assets/windows/bin"),
            ("text-x-generic", "assets/windows/document"),
        ],
        Style::Macos => &[
            ("pcmanfm-qt", "assets/mac/files"),
            ("user-trash", "assets/mac/trash"),
        ],
        Style::Xp => &[
            ("pcmanfm-qt", "modules/luna/folder"),
            ("user-trash", "modules/luna/trash"),
            ("computer", "modules/luna/computer"),
            ("network-workgroup", "modules/luna/network"),
            ("text-x-generic", "modules/luna/paper"),
        ],
        Style::Classic => &[
            ("pcmanfm-qt", "modules/classic/art/folder"),
            ("user-trash", "modules/classic/art/trash"),
            ("computer", "modules/classic/art/computer"),
            ("user-desktop", "modules/classic/art/desktop"),
            ("user-home", "modules/classic/art/documents"),
            ("text-x-generic", "modules/classic/art/document"),
        ],
        _ => &[],
    };
    for (id, path) in assets {
        icon(id, &asset(paths, &format!("shell/{path}.svg"))?)?;
    }
    let index = format!(
        "[Icon Theme]\nName={name}\nInherits={fallback},Adwaita,hicolor\nDirectories=scalable\n\n[scalable]\nType=Scalable\nSize=48\nMinSize=8\nMaxSize=512\n"
    );
    save(&dir.join("index.theme"), &index)?;
    Ok(name)
}
