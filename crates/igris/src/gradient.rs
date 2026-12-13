use crate::color::{Oklch, Rgb};
use crate::palette::Mode;
use image::{ImageBuffer, Rgb as Pixel};
use std::path::Path;

const BAYER: [[f32; 4]; 4] = [
    [0.0, 8.0, 2.0, 10.0],
    [12.0, 4.0, 14.0, 6.0],
    [3.0, 11.0, 1.0, 9.0],
    [15.0, 7.0, 13.0, 5.0],
];

fn mix(a: [f32; 3], b: [f32; 3], t: f32) -> [f32; 3] {
    [
        a[0] + (b[0] - a[0]) * t,
        a[1] + (b[1] - a[1]) * t,
        a[2] + (b[2] - a[2]) * t,
    ]
}

fn float(rgb: Rgb) -> [f32; 3] {
    [rgb.0 as f32, rgb.1 as f32, rgb.2 as f32]
}

fn smooth(t: f32) -> f32 {
    let t = t.clamp(0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}

pub fn render(seed: Oklch, mode: Mode, width: u32, height: u32) -> ImageBuffer<Pixel<u8>, Vec<u8>> {
    let dark = mode == Mode::Dark;
    let base = float(Oklch::new(if dark { 0.14 } else { 0.95 }, 0.02, seed.h).rgb());
    let deep = float(Oklch::new(if dark { 0.24 } else { 0.86 }, 0.07, seed.h + 20.0).rgb());
    let glow = float(Oklch::new(if dark { 0.42 } else { 0.80 }, 0.12, seed.h - 40.0).rgb());
    let aspect = width as f32 / height as f32;
    ImageBuffer::from_fn(width, height, |x, y| {
        let u = x as f32 / width as f32;
        let v = y as f32 / height as f32;
        let diagonal = smooth((u * 0.6 + v * 0.4) * 1.1 - 0.05);
        let dx = (u - 0.78) * aspect;
        let dy = v - 0.22;
        let halo = smooth(1.0 - (dx * dx + dy * dy).sqrt() / 0.9);
        let color = mix(mix(base, deep, diagonal), glow, halo * 0.55);
        let dither = BAYER[(y % 4) as usize][(x % 4) as usize] / 16.0 - 0.5;
        Pixel(color.map(|c| (c + dither).round().clamp(0.0, 255.0) as u8))
    })
}

pub fn write(seed: Oklch, mode: Mode, path: &Path) -> Result<(), String> {
    render(seed, mode, 2560, 1600)
        .save(path)
        .map_err(|e| format!("cannot write {}: {e}", path.display()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn follows_mode_brightness() {
        let seed = Oklch::new(0.6, 0.15, 250.0);
        let dark = render(seed, Mode::Dark, 64, 40);
        let light = render(seed, Mode::Light, 64, 40);
        let sum = |img: &ImageBuffer<Pixel<u8>, Vec<u8>>| {
            img.pixels()
                .map(|p| p.0.iter().map(|&c| c as u64).sum::<u64>())
                .sum::<u64>()
        };
        assert!(sum(&dark) * 3 < sum(&light));
    }

    #[test]
    fn has_requested_size() {
        let img = render(Oklch::new(0.6, 0.1, 30.0), Mode::Dark, 33, 17);
        assert_eq!(img.dimensions(), (33, 17));
    }
}
