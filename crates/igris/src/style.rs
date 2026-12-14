#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Style {
    Windows,
    Classic,
    Macos,
    Gnome,
    Kde,
}

impl Style {
    pub fn parse(text: &str) -> Option<Self> {
        match text.trim().to_ascii_lowercase().as_str() {
            "windows" | "win" => Some(Self::Windows),
            "2000" | "win2000" | "windows2000" | "w2k" => Some(Self::Classic),
            "macos" | "mac" => Some(Self::Macos),
            "gnome" => Some(Self::Gnome),
            "kde" | "plasma" => Some(Self::Kde),
            _ => None,
        }
    }

    pub fn name(self) -> &'static str {
        match self {
            Self::Windows => "windows",
            Self::Classic => "2000",
            Self::Macos => "macos",
            Self::Gnome => "gnome",
            Self::Kde => "kde",
        }
    }

    pub fn radius(self) -> u32 {
        match self {
            Self::Windows => 8,
            Self::Classic => 0,
            Self::Macos => 12,
            Self::Gnome => 12,
            Self::Kde => 6,
        }
    }

    pub fn control(self) -> u32 {
        match self {
            Self::Windows => 4,
            Self::Classic => 0,
            Self::Macos => 6,
            Self::Gnome => 8,
            Self::Kde => 3,
        }
    }

    pub fn gaps(self) -> u32 {
        match self {
            Self::Windows => 6,
            Self::Classic => 0,
            Self::Macos => 10,
            Self::Gnome => 8,
            Self::Kde => 4,
        }
    }

    pub fn font(self) -> &'static str {
        match self {
            Self::Classic => "Liberation Sans",
            Self::Windows | Self::Macos => "Inter",
            Self::Gnome => "Adwaita Sans",
            Self::Kde => "Noto Sans",
        }
    }

    pub fn buttons(self) -> &'static str {
        match self {
            Self::Macos => "close,minimize,maximize:",
            Self::Gnome => "appmenu:close",
            Self::Windows | Self::Classic | Self::Kde => "appmenu:minimize,maximize,close",
        }
    }

    pub fn shadow(self) -> u32 {
        match self {
            Self::Windows => 20,
            Self::Classic => 0,
            Self::Macos => 34,
            Self::Gnome => 24,
            Self::Kde => 16,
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
        assert_eq!(
            (
                style.radius(),
                style.control(),
                style.gaps(),
                style.shadow()
            ),
            (0, 0, 0, 0)
        );
    }

    const ALL: [Style; 4] = [Style::Windows, Style::Macos, Style::Gnome, Style::Kde];

    #[test]
    fn modern_names_round_trip_and_corners_are_rounded() {
        for style in ALL {
            assert_eq!(Style::parse(style.name()), Some(style));
            assert!(style.radius() >= 6 && style.control() >= 3);
        }
        assert_eq!(Style::parse("Mac"), Some(Style::Macos));
        assert_eq!(Style::parse("beos"), None);
    }
}
