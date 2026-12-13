#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Rgb(pub u8, pub u8, pub u8);

#[derive(Clone, Copy, Debug)]
pub struct Oklch {
    pub l: f32,
    pub c: f32,
    pub h: f32,
}

fn decode(v: u8) -> f32 {
    let v = v as f32 / 255.0;
    if v <= 0.04045 {
        v / 12.92
    } else {
        ((v + 0.055) / 1.055).powf(2.4)
    }
}

fn encode(v: f32) -> u8 {
    let v = v.clamp(0.0, 1.0);
    let v = if v <= 0.003_130_8 {
        v * 12.92
    } else {
        1.055 * v.powf(1.0 / 2.4) - 0.055
    };
    (v * 255.0).round() as u8
}

pub fn oklab(rgb: Rgb) -> [f32; 3] {
    let (r, g, b) = (decode(rgb.0), decode(rgb.1), decode(rgb.2));
    let l = (0.412_221_47 * r + 0.536_332_54 * g + 0.051_445_99 * b).cbrt();
    let m = (0.211_903_5 * r + 0.680_699_5 * g + 0.107_396_96 * b).cbrt();
    let s = (0.088_302_46 * r + 0.281_718_85 * g + 0.629_978_7 * b).cbrt();
    [
        0.210_454_26 * l + 0.793_617_8 * m - 0.004_072_047 * s,
        1.977_998_5 * l - 2.428_592_2 * m + 0.450_593_7 * s,
        0.025_904_037 * l + 0.782_771_77 * m - 0.808_675_77 * s,
    ]
}

fn linear(lab: [f32; 3]) -> [f32; 3] {
    let [l, a, b] = lab;
    let l2 = (l + 0.396_337_78 * a + 0.215_803_76 * b).powi(3);
    let m2 = (l - 0.105_561_346 * a - 0.063_854_17 * b).powi(3);
    let s2 = (l - 0.089_484_18 * a - 1.291_485_5 * b).powi(3);
    [
        4.076_741_7 * l2 - 3.307_711_6 * m2 + 0.230_969_94 * s2,
        -1.268_438 * l2 + 2.609_757_4 * m2 - 0.341_319_38 * s2,
        -0.004_196_086 * l2 - 0.703_418_6 * m2 + 1.707_614_7 * s2,
    ]
}

impl Oklch {
    pub fn new(l: f32, c: f32, h: f32) -> Self {
        Self {
            l: l.clamp(0.0, 1.0),
            c: c.max(0.0),
            h: h.rem_euclid(360.0),
        }
    }

    pub fn from_lab(lab: [f32; 3]) -> Self {
        let c = (lab[1] * lab[1] + lab[2] * lab[2]).sqrt();
        Self::new(lab[0], c, lab[2].atan2(lab[1]).to_degrees())
    }

    fn lab(&self, c: f32) -> [f32; 3] {
        let h = self.h.to_radians();
        [self.l, c * h.cos(), c * h.sin()]
    }

    fn fits(&self, c: f32) -> bool {
        linear(self.lab(c))
            .iter()
            .all(|v| (-0.000_1..=1.000_1).contains(v))
    }

    pub fn rgb(&self) -> Rgb {
        let mut c = self.c;
        if !self.fits(c) {
            let (mut lo, mut hi) = (0.0, c);
            for _ in 0..24 {
                let mid = (lo + hi) / 2.0;
                if self.fits(mid) {
                    lo = mid;
                } else {
                    hi = mid;
                }
            }
            c = lo;
        }
        let [r, g, b] = linear(self.lab(c));
        Rgb(encode(r), encode(g), encode(b))
    }
}

impl Rgb {
    pub fn hex(&self) -> String {
        format!("#{:02x}{:02x}{:02x}", self.0, self.1, self.2)
    }

    pub fn parse(text: &str) -> Option<Self> {
        let text = text.trim().trim_start_matches('#');
        if text.len() != 6 {
            return None;
        }
        let byte = |i: usize| u8::from_str_radix(&text[i..i + 2], 16).ok();
        Some(Self(byte(0)?, byte(2)?, byte(4)?))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn hex_round_trip() {
        let rgb = Rgb::parse("#3a7bd5").unwrap();
        assert_eq!(rgb.hex(), "#3a7bd5");
        assert!(Rgb::parse("#12345").is_none());
        assert!(Rgb::parse("zzzzzz").is_none());
    }

    #[test]
    fn oklab_round_trip() {
        for rgb in [
            Rgb(0, 0, 0),
            Rgb(255, 255, 255),
            Rgb(200, 40, 90),
            Rgb(12, 180, 77),
        ] {
            let back = Oklch::from_lab(oklab(rgb)).rgb();
            assert!((back.0 as i32 - rgb.0 as i32).abs() <= 1);
            assert!((back.1 as i32 - rgb.1 as i32).abs() <= 1);
            assert!((back.2 as i32 - rgb.2 as i32).abs() <= 1);
        }
    }

    #[test]
    fn white_is_neutral() {
        let lch = Oklch::from_lab(oklab(Rgb(255, 255, 255)));
        assert!((lch.l - 1.0).abs() < 0.001);
        assert!(lch.c < 0.001);
    }

    #[test]
    fn out_of_gamut_is_mapped() {
        let rgb = Oklch::new(0.7, 0.5, 140.0).rgb();
        let lch = Oklch::from_lab(oklab(rgb));
        assert!((lch.l - 0.7).abs() < 0.02);
    }
}
