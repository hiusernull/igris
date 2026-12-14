use crate::color::{Oklch, Rgb, oklab};
use std::path::Path;

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Mode {
    Dark,
    Light,
}

impl Mode {
    pub fn parse(text: &str) -> Option<Self> {
        match text.trim() {
            "dark" => Some(Self::Dark),
            "light" => Some(Self::Light),
            _ => None,
        }
    }

    pub fn name(&self) -> &'static str {
        match self {
            Self::Dark => "dark",
            Self::Light => "light",
        }
    }

    pub fn flip(&self) -> Self {
        match self {
            Self::Dark => Self::Light,
            Self::Light => Self::Dark,
        }
    }
}

pub const FALLBACK: Oklch = Oklch {
    l: 0.6,
    c: 0.04,
    h: 255.0,
};

const BINS: usize = 36;

pub fn extract(path: &Path) -> Result<Oklch, String> {
    let image = image::open(path)
        .map_err(|e| format!("cannot read {}: {e}", path.display()))?
        .thumbnail(96, 96)
        .to_rgb8();
    let mut weight = [0f32; BINS];
    let mut sums = [[0f32; 3]; BINS];
    for pixel in image.pixels() {
        let lab = oklab(Rgb(pixel[0], pixel[1], pixel[2]));
        let chroma = lab[1].hypot(lab[2]);
        if chroma < 0.03 || !(0.12..=0.95).contains(&lab[0]) {
            continue;
        }
        let hue = lab[2].atan2(lab[1]).to_degrees().rem_euclid(360.0);
        let bin = (hue / (360.0 / BINS as f32)) as usize % BINS;
        weight[bin] += chroma;
        for (sum, value) in sums[bin].iter_mut().zip(lab) {
            *sum += value * chroma;
        }
    }
    let total: f32 = weight.iter().sum();
    if total < 1.0 {
        return Ok(FALLBACK);
    }
    let score =
        |i: usize| weight[(i + BINS - 1) % BINS] * 0.5 + weight[i] + weight[(i + 1) % BINS] * 0.5;
    let best = (0..BINS)
        .max_by(|a, b| score(*a).total_cmp(&score(*b)))
        .unwrap_or(0);
    let lab = sums[best].map(|v| v / weight[best]);
    Ok(Oklch::from_lab(lab))
}

fn drift(hue: f32, seed: f32) -> f32 {
    let delta = (seed - hue + 540.0).rem_euclid(360.0) - 180.0;
    hue + delta * 0.15
}

pub fn build(seed: Oklch, mode: Mode, flat: bool) -> Vec<(String, Rgb)> {
    let dark = mode == Mode::Dark;
    let pick = |d: f32, l: f32| if dark { d } else { l };
    let accent = seed.c.clamp(0.07, 0.17);
    let h = seed.h;
    let mut colors = Vec::with_capacity(64);
    let mut put = |name: &str, l: f32, c: f32, hue: f32| {
        colors.push((name.to_string(), Oklch::new(l, c, hue).rgb()));
    };

    let tones = [
        ("primary", accent, h),
        ("secondary", 0.045, h),
        ("tertiary", accent * 0.75, h + 70.0),
        ("error", 0.17, 27.0),
    ];
    for (name, c, hue) in tones {
        let upper = name[..1].to_uppercase() + &name[1..];
        put(name, pick(0.80, 0.50), c, hue);
        put(&format!("on{upper}"), pick(0.24, 0.98), c * 0.3, hue);
        put(&format!("{name}Container"), pick(0.36, 0.88), c * 0.7, hue);
        put(
            &format!("on{upper}Container"),
            pick(0.92, 0.24),
            c * 0.5,
            hue,
        );
    }

    let neutral = [
        ("background", 0.15, 0.985, 0.010),
        ("surface", 0.15, 0.985, 0.010),
        ("surfaceDim", 0.12, 0.93, 0.010),
        ("surfaceBright", 0.27, 0.99, 0.010),
        ("surfaceContainerLowest", 0.11, 1.0, 0.008),
        ("surfaceContainerLow", 0.17, 0.965, 0.012),
        ("surfaceContainer", 0.19, 0.95, 0.014),
        ("surfaceContainerHigh", 0.225, 0.935, 0.016),
        ("surfaceContainerHighest", 0.26, 0.92, 0.018),
        ("onBackground", 0.93, 0.20, 0.010),
        ("onSurface", 0.93, 0.20, 0.010),
        ("onSurfaceVariant", 0.80, 0.40, 0.020),
        ("outline", 0.58, 0.56, 0.020),
        ("outlineVariant", 0.35, 0.82, 0.015),
        ("inverseSurface", 0.92, 0.25, 0.010),
        ("inverseOnSurface", 0.25, 0.95, 0.010),
        ("shadow", 0.0, 0.0, 0.0),
        ("scrim", 0.0, 0.0, 0.0),
    ];
    let gray = [
        ("background", 0.243, 0.965),
        ("surface", 0.243, 0.965),
        ("surfaceDim", 0.218, 0.93),
        ("surfaceBright", 0.38, 0.99),
        ("surfaceContainerLowest", 0.218, 1.0),
        ("surfaceContainerLow", 0.262, 0.98),
        ("surfaceContainer", 0.29, 0.972),
        ("surfaceContainerHigh", 0.322, 0.95),
        ("surfaceContainerHighest", 0.355, 0.925),
        ("onBackground", 1.0, 0.21),
        ("onSurface", 1.0, 0.21),
        ("onSurfaceVariant", 0.83, 0.47),
        ("outline", 0.64, 0.58),
        ("outlineVariant", 0.40, 0.86),
        ("inverseSurface", 0.92, 0.25),
        ("inverseOnSurface", 0.25, 0.95),
        ("shadow", 0.0, 0.0),
        ("scrim", 0.0, 0.0),
    ];
    if flat {
        for (name, d, l) in gray {
            put(name, pick(d, l), 0.0, h);
        }
    } else {
        for (name, d, l, c) in neutral {
            put(name, pick(d, l), c, h);
        }
    }
    put("inversePrimary", pick(0.50, 0.80), accent, h);

    let hues = [25.0, 145.0, 90.0, 255.0, 330.0, 200.0];
    put("term0", 0.30, 0.015, h);
    for (i, hue) in hues.iter().enumerate() {
        put(
            &format!("term{}", i + 1),
            pick(0.72, 0.52),
            0.13,
            drift(*hue, h),
        );
    }
    put("term7", 0.85, 0.010, h);
    put("term8", 0.45, 0.015, h);
    for (i, hue) in hues.iter().enumerate() {
        put(
            &format!("term{}", i + 9),
            pick(0.82, 0.44),
            0.15,
            drift(*hue, h),
        );
    }
    put("term15", 0.96, 0.008, h);
    colors
}

#[cfg(test)]
mod tests {
    use super::*;

    fn luminance(rgb: Rgb) -> f32 {
        let f = |v: u8| {
            let v = v as f32 / 255.0;
            if v <= 0.04045 {
                v / 12.92
            } else {
                ((v + 0.055) / 1.055).powf(2.4)
            }
        };
        0.2126 * f(rgb.0) + 0.7152 * f(rgb.1) + 0.0722 * f(rgb.2)
    }

    fn contrast(a: Rgb, b: Rgb) -> f32 {
        let (x, y) = (luminance(a), luminance(b));
        (x.max(y) + 0.05) / (x.min(y) + 0.05)
    }

    fn get(colors: &[(String, Rgb)], name: &str) -> Rgb {
        colors.iter().find(|(n, _)| n == name).unwrap().1
    }

    #[test]
    fn roles_are_complete() {
        let colors = build(FALLBACK, Mode::Dark, false);
        for name in [
            "primary",
            "onPrimary",
            "surface",
            "onSurface",
            "errorContainer",
            "term0",
            "term15",
        ] {
            get(&colors, name);
        }
        assert_eq!(
            colors.iter().filter(|(n, _)| n.starts_with("term")).count(),
            16
        );
    }

    #[test]
    fn text_is_readable_for_any_hue() {
        for mode in [Mode::Dark, Mode::Light] {
            for hue in (0..360).step_by(30) {
                let colors = build(Oklch::new(0.6, 0.2, hue as f32), mode, hue % 60 == 0);
                for (fg, bg) in [
                    ("onSurface", "surface"),
                    ("onPrimary", "primary"),
                    ("onPrimaryContainer", "primaryContainer"),
                    ("onSurfaceVariant", "surfaceContainer"),
                ] {
                    let ratio = contrast(get(&colors, fg), get(&colors, bg));
                    assert!(ratio >= 4.5, "{fg} on {bg} at hue {hue}: {ratio}");
                }
            }
        }
    }
}
