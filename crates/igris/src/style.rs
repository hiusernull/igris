#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Style {
    Windows,
    Classic,
    Macos,
    Gnome,
    Kde,
    Hyprland,
    Terminal,
    Xp,
}

impl Style {
    pub fn parse(text: &str) -> Option<Self> {
        match text.trim().to_ascii_lowercase().as_str() {
            "windows" | "win" => Some(Self::Windows),
            "2000" | "win2000" | "windows2000" | "w2k" => Some(Self::Classic),
            "macos" | "mac" => Some(Self::Macos),
            "hyprland" | "hypr" => Some(Self::Hyprland),
            "terminal" | "tty" => Some(Self::Terminal),
            "gnome" => Some(Self::Gnome),
            "kde" | "plasma" => Some(Self::Kde),
            "xp" | "winxp" | "windowsxp" | "windows-xp" | "luna" => Some(Self::Xp),
            _ => None,
        }
    }

    pub fn name(self) -> &'static str {
        match self {
            Self::Windows => "windows",
            Self::Classic => "2000",
            Self::Macos => "macos",
            Self::Hyprland => "hyprland",
            Self::Terminal => "terminal",
            Self::Gnome => "gnome",
            Self::Kde => "kde",
            Self::Xp => "xp",
        }
    }

    pub fn radius(self) -> u32 {
        match self {
            Self::Windows => 8,
            Self::Classic | Self::Terminal => 0,
            Self::Macos => 12,
            Self::Hyprland => 14,
            Self::Gnome => 12,
            Self::Kde | Self::Xp => 6,
        }
    }

    pub fn control(self) -> u32 {
        match self {
            Self::Windows => 4,
            Self::Classic | Self::Terminal => 0,
            Self::Macos => 6,
            Self::Gnome | Self::Hyprland => 8,
            Self::Kde | Self::Xp => 3,
        }
    }

    pub fn gaps(self) -> u32 {
        match self {
            Self::Windows => 6,
            Self::Classic | Self::Terminal => 0,
            Self::Macos => 10,
            Self::Gnome | Self::Hyprland => 8,
            Self::Kde => 4,
            Self::Xp => 0,
        }
    }

    pub fn application_colors(self, dark: bool) -> &'static [(&'static str, u32)] {
        match self {
            Self::Classic => &[
                ("surface", 0xd4d0c8),
                ("surfaceContainerLowest", 0xffffff),
                ("surfaceContainerLow", 0xffffff),
                ("surfaceContainer", 0xd4d0c8),
                ("surfaceContainerHigh", 0xd4d0c8),
                ("surfaceContainerHighest", 0xffffff),
                ("onSurface", 0x000000),
                ("onSurfaceVariant", 0x636363),
                ("outlineVariant", 0x808080),
                ("primary", 0x0a246a),
                ("onPrimary", 0xffffff),
                ("primaryContainer", 0x0a246a),
                ("onPrimaryContainer", 0xffffff),
            ],
            Self::Xp => &[
                ("primary", 0x316ac5),
                ("onPrimary", 0xffffff),
                ("primaryContainer", 0x316ac5),
                ("onPrimaryContainer", 0xffffff),
            ],
            Self::Macos if dark => &[
                ("surface", 0x272729),
                ("surfaceContainerLowest", 0x1e1e20),
                ("surfaceContainerLow", 0x1e1e20),
                ("surfaceContainer", 0x303033),
                ("surfaceContainerHigh", 0x37373a),
                ("surfaceContainerHighest", 0x454548),
                ("onSurface", 0xf5f5f7),
                ("onSurfaceVariant", 0xc7c7cc),
                ("outlineVariant", 0x454548),
                ("primary", 0x087ff5),
                ("onPrimary", 0xffffff),
            ],
            Self::Macos => &[
                ("surface", 0xf4f4f6),
                ("surfaceContainerLowest", 0xffffff),
                ("surfaceContainerLow", 0xffffff),
                ("surfaceContainer", 0xececef),
                ("surfaceContainerHigh", 0xffffff),
                ("surfaceContainerHighest", 0xe5e5ea),
                ("onSurface", 0x1d1d1f),
                ("onSurfaceVariant", 0x636366),
                ("outlineVariant", 0xd1d1d6),
                ("primary", 0x087ff5),
                ("onPrimary", 0xffffff),
            ],
            _ => &[],
        }
    }

    pub fn font(self) -> &'static str {
        match self {
            Self::Classic => "Liberation Sans",
            Self::Windows | Self::Macos | Self::Hyprland => "Inter",
            Self::Terminal => "monospace",
            Self::Gnome => "Adwaita Sans",
            Self::Kde => "Noto Sans",
            Self::Xp => "Liberation Sans",
        }
    }

    pub fn buttons(self) -> &'static str {
        match self {
            Self::Macos => "close,minimize,maximize:",
            Self::Gnome => "appmenu:close",
            Self::Windows
            | Self::Classic
            | Self::Kde
            | Self::Xp
            | Self::Hyprland
            | Self::Terminal => "appmenu:minimize,maximize,close",
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn classic_has_square_edges_and_no_effects() {
        let style = Style::Classic;
        for name in [style.name(), "Win2000", "Windows2000", "w2k"] {
            assert_eq!(Style::parse(name), Some(style));
        }
        assert_eq!((style.radius(), style.control(), style.gaps()), (0, 0, 0));
    }

    const ALL: [Style; 6] = [
        Style::Windows,
        Style::Macos,
        Style::Gnome,
        Style::Kde,
        Style::Hyprland,
        Style::Xp,
    ];

    #[test]
    fn modern_names_round_trip_and_corners_are_rounded() {
        for style in ALL {
            assert_eq!(Style::parse(style.name()), Some(style));
            assert!(style.radius() >= 6 && style.control() >= 3);
        }
        assert_eq!(Style::parse("Mac"), Some(Style::Macos));
        assert_eq!(Style::parse("windowsxp"), Some(Style::Xp));
        assert_eq!(Style::parse("luna"), Some(Style::Xp));
        assert_eq!(Style::parse("win"), Some(Style::Windows));
        assert_eq!(Style::parse("beos"), None);
    }
}
