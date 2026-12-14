#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub enum Style {
    Windows,
    Macos,
    Gnome,
    Kde,
    Xp,
}

impl Style {
    pub fn parse(text: &str) -> Option<Self> {
        match text.trim().to_ascii_lowercase().as_str() {
            "windows" | "win" => Some(Self::Windows),
            "macos" | "mac" => Some(Self::Macos),
            "gnome" => Some(Self::Gnome),
            "kde" | "plasma" => Some(Self::Kde),
            "xp" | "winxp" | "windows-xp" | "windowsxp" => Some(Self::Xp),
            _ => None,
        }
    }

    pub fn name(self) -> &'static str {
        match self {
            Self::Windows => "windows",
            Self::Macos => "macos",
            Self::Gnome => "gnome",
            Self::Kde => "kde",
            Self::Xp => "xp",
        }
    }

    pub fn radius(self) -> u32 {
        match self {
            Self::Windows => 8,
            Self::Macos => 12,
            Self::Gnome => 12,
            Self::Kde => 6,
            Self::Xp => 6,
        }
    }

    pub fn control(self) -> u32 {
        match self {
            Self::Windows => 4,
            Self::Macos => 6,
            Self::Gnome => 8,
            Self::Kde => 3,
            Self::Xp => 3,
        }
    }

    pub fn gaps(self) -> u32 {
        match self {
            Self::Windows => 6,
            Self::Macos => 10,
            Self::Gnome => 8,
            Self::Kde => 4,
            Self::Xp => 4,
        }
    }

    pub fn font(self) -> &'static str {
        match self {
            Self::Windows | Self::Macos => "Inter",
            Self::Gnome => "Adwaita Sans",
            Self::Kde => "Noto Sans",
            Self::Xp => "Liberation Sans",
        }
    }

    pub fn buttons(self) -> &'static str {
        match self {
            Self::Macos => "close,minimize,maximize:",
            Self::Gnome => "appmenu:close",
            Self::Windows | Self::Kde | Self::Xp => "appmenu:minimize,maximize,close",
        }
    }

    pub fn shadow(self) -> u32 {
        match self {
            Self::Windows => 20,
            Self::Macos => 34,
            Self::Gnome => 24,
            Self::Kde => 16,
            Self::Xp => 14,
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const ALL: [Style; 5] = [
        Style::Windows,
        Style::Macos,
        Style::Gnome,
        Style::Kde,
        Style::Xp,
    ];

    #[test]
    fn names_round_trip_and_corners_are_never_square() {
        for style in ALL {
            assert_eq!(Style::parse(style.name()), Some(style));
            assert!(style.radius() >= 6 && style.control() >= 3);
        }
        assert_eq!(Style::parse("Mac"), Some(Style::Macos));
        assert_eq!(Style::parse("winxp"), Some(Style::Xp));
        assert_eq!(Style::parse("windows-xp"), Some(Style::Xp));
        assert_eq!(Style::parse("WindowsXP"), Some(Style::Xp));
        assert_eq!(Style::parse("beos"), None);
    }
}
