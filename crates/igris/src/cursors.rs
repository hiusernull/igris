use crate::paths::Paths;
use std::fs;
use std::os::unix::fs::symlink;
use std::path::{Path, PathBuf};

pub const THEME: &str = "Igris";
const SIZES: [u32; 4] = [24, 32, 48, 64];
const GRID: f64 = 24.0;
const WHITE: [u8; 3] = [255, 255, 255];
const BLACK: [u8; 3] = [0, 0, 0];
const BLUE: [u8; 3] = [0, 120, 212];
const RED: [u8; 3] = [232, 17, 35];

type Point = (f64, f64);

enum Part {
    Polygon(Vec<Point>),
    Ring(Point, f64, f64),
}

struct Layer {
    parts: Vec<Part>,
    fill: [u8; 3],
    line: [u8; 3],
}

struct Cursor {
    names: &'static [&'static str],
    hot: Point,
    layers: Vec<Layer>,
}

pub fn home(paths: &Paths) -> PathBuf {
    paths.home.join(".local/share/icons").join(THEME)
}

pub fn ready(paths: &Paths) -> bool {
    home(paths).join("cursors/default").exists()
}

pub fn run(paths: &Paths) -> Result<(), String> {
    let dir = home(paths);
    write(&dir)?;
    println!("{}", dir.display());
    Ok(())
}

pub fn write(dir: &Path) -> Result<(), String> {
    let cursors = dir.join("cursors");
    let _ = fs::remove_dir_all(&cursors);
    fs::create_dir_all(&cursors).map_err(|e| format!("{}: {e}", cursors.display()))?;
    fs::write(
        dir.join("index.theme"),
        "[Icon Theme]\nName=Igris\nComment=Light arrow pointers with a dark outline\nInherits=Adwaita\n",
    )
    .map_err(|e| e.to_string())?;
    for cursor in set() {
        let first = cursor.names[0];
        fs::write(cursors.join(first), file(&cursor)).map_err(|e| e.to_string())?;
        for name in &cursor.names[1..] {
            symlink(first, cursors.join(name)).map_err(|e| e.to_string())?;
        }
    }
    Ok(())
}

fn file(cursor: &Cursor) -> Vec<u8> {
    let mut out = Vec::new();
    out.extend_from_slice(b"Xcur");
    for value in [16u32, 0x10000, SIZES.len() as u32] {
        out.extend_from_slice(&value.to_le_bytes());
    }
    let mut position = 16 + 12 * SIZES.len() as u32;
    for size in SIZES {
        for value in [0xfffd_0002u32, size, position] {
            out.extend_from_slice(&value.to_le_bytes());
        }
        position += 36 + size * size * 4;
    }
    for size in SIZES {
        let scale = size as f64 / GRID;
        let hot = ((cursor.hot.0 * scale) as u32, (cursor.hot.1 * scale) as u32);
        for value in [36u32, 0xfffd_0002, size, 1, size, size, hot.0, hot.1, 0] {
            out.extend_from_slice(&value.to_le_bytes());
        }
        out.extend_from_slice(&draw(cursor, size));
    }
    out
}

#[cfg(test)]
fn draw_arrow(size: u32) -> Vec<u8> {
    draw(&set()[0], size)
}

fn draw(cursor: &Cursor, size: u32) -> Vec<u8> {
    let scale = GRID / size as f64;
    let stroke = 1.1;
    let mut out = Vec::with_capacity((size * size * 4) as usize);
    for y in 0..size {
        for x in 0..size {
            let mut sum = [0.0f64; 4];
            for sy in 0..4 {
                for sx in 0..4 {
                    let point = (
                        (x as f64 + (sx as f64 + 0.5) / 4.0) * scale,
                        (y as f64 + (sy as f64 + 0.5) / 4.0) * scale,
                    );
                    if let Some(color) = sample(cursor, point, stroke) {
                        for (total, part) in sum.iter_mut().zip(color) {
                            *total += part as f64;
                        }
                        sum[3] += 255.0;
                    }
                }
            }
            let pixel = [sum[2] / 16.0, sum[1] / 16.0, sum[0] / 16.0, sum[3] / 16.0];
            out.extend(pixel.map(|v| v.round() as u8));
        }
    }
    out
}

fn sample(cursor: &Cursor, point: Point, stroke: f64) -> Option<[u8; 3]> {
    for layer in cursor.layers.iter().rev() {
        if layer.parts.iter().any(|part| inside(part, point)) {
            return Some(layer.fill);
        }
    }
    for layer in cursor.layers.iter().rev() {
        if layer
            .parts
            .iter()
            .any(|part| distance(part, point) <= stroke)
        {
            return Some(layer.line);
        }
    }
    None
}

fn inside(part: &Part, point: Point) -> bool {
    match part {
        Part::Ring(center, outer, inner) => {
            let d = (point.0 - center.0).hypot(point.1 - center.1);
            d <= *outer && d >= *inner
        }
        Part::Polygon(points) => {
            let mut hit = false;
            let mut last = points[points.len() - 1];
            for &next in points {
                if (next.1 > point.1) != (last.1 > point.1)
                    && point.0 < (last.0 - next.0) * (point.1 - next.1) / (last.1 - next.1) + next.0
                {
                    hit = !hit;
                }
                last = next;
            }
            hit
        }
    }
}

fn distance(part: &Part, point: Point) -> f64 {
    match part {
        Part::Ring(center, outer, inner) => {
            let d = (point.0 - center.0).hypot(point.1 - center.1);
            (d - outer).abs().min((d - inner).abs())
        }
        Part::Polygon(points) => {
            let mut best = f64::MAX;
            let mut last = points[points.len() - 1];
            for &next in points {
                let (dx, dy) = (next.0 - last.0, next.1 - last.1);
                let length = dx * dx + dy * dy;
                let t = if length == 0.0 {
                    0.0
                } else {
                    (((point.0 - last.0) * dx + (point.1 - last.1) * dy) / length).clamp(0.0, 1.0)
                };
                best = best.min((point.0 - last.0 - t * dx).hypot(point.1 - last.1 - t * dy));
                last = next;
            }
            best
        }
    }
}

fn turn(points: &[Point], degrees: f64) -> Vec<Point> {
    let (sin, cos) = degrees.to_radians().sin_cos();
    points
        .iter()
        .map(|(x, y)| {
            let (dx, dy) = (x - 12.0, y - 12.0);
            (12.0 + dx * cos - dy * sin, 12.0 + dx * sin + dy * cos)
        })
        .collect()
}

fn shift(points: &[Point], by: Point, scale: f64) -> Vec<Point> {
    points
        .iter()
        .map(|(x, y)| (x * scale + by.0, y * scale + by.1))
        .collect()
}

fn bar(a: Point, b: Point) -> Part {
    Part::Polygon(vec![a, (b.0, a.1), b, (a.0, b.1)])
}

fn light(parts: Vec<Part>) -> Layer {
    Layer {
        parts,
        fill: WHITE,
        line: BLACK,
    }
}

fn set() -> Vec<Cursor> {
    let arrow = vec![
        (1.5, 1.5),
        (1.5, 18.0),
        (5.4, 14.4),
        (8.0, 20.6),
        (10.6, 19.5),
        (8.0, 13.4),
        (13.4, 13.4),
    ];
    let double = vec![
        (2.0, 12.0),
        (6.5, 7.5),
        (6.5, 10.8),
        (17.5, 10.8),
        (17.5, 7.5),
        (22.0, 12.0),
        (17.5, 16.5),
        (17.5, 13.2),
        (6.5, 13.2),
        (6.5, 16.5),
    ];
    let hand = vec![
        Part::Polygon(vec![
            (9.0, 3.0),
            (10.2, 2.0),
            (11.6, 2.0),
            (12.8, 3.0),
            (12.8, 13.0),
            (9.0, 13.0),
        ]),
        Part::Polygon(vec![
            (9.0, 10.0),
            (18.6, 10.4),
            (20.2, 12.4),
            (20.2, 17.0),
            (18.2, 22.0),
            (10.0, 22.0),
            (5.4, 16.2),
            (5.4, 13.6),
            (7.4, 13.0),
            (9.0, 14.6),
        ]),
    ];
    let slash = turn(
        &[(4.0, 10.9), (20.0, 10.9), (20.0, 13.1), (4.0, 13.1)],
        45.0,
    );
    vec![
        Cursor {
            names: &[
                "default",
                "left_ptr",
                "arrow",
                "top_left_arrow",
                "context-menu",
                "help",
                "question_arrow",
                "left_ptr_help",
                "copy",
                "alias",
                "dnd-copy",
                "dnd-link",
            ],
            hot: (1.5, 1.5),
            layers: vec![light(vec![Part::Polygon(arrow.clone())])],
        },
        Cursor {
            names: &[
                "pointer",
                "hand1",
                "hand2",
                "pointing_hand",
                "grab",
                "grabbing",
                "openhand",
                "closedhand",
                "dnd-move",
            ],
            hot: (10.8, 2.0),
            layers: vec![light(hand)],
        },
        Cursor {
            names: &["text", "xterm", "ibeam"],
            hot: (12.0, 12.0),
            layers: vec![light(vec![
                bar((11.3, 3.5), (12.7, 20.5)),
                bar((8.6, 2.6), (15.4, 3.9)),
                bar((8.6, 20.1), (15.4, 21.4)),
            ])],
        },
        Cursor {
            names: &[
                "ew-resize",
                "col-resize",
                "e-resize",
                "w-resize",
                "sb_h_double_arrow",
                "left_side",
                "right_side",
                "h_double_arrow",
                "size_hor",
                "split_h",
            ],
            hot: (12.0, 12.0),
            layers: vec![light(vec![Part::Polygon(double.clone())])],
        },
        Cursor {
            names: &[
                "ns-resize",
                "row-resize",
                "n-resize",
                "s-resize",
                "sb_v_double_arrow",
                "top_side",
                "bottom_side",
                "v_double_arrow",
                "size_ver",
                "split_v",
            ],
            hot: (12.0, 12.0),
            layers: vec![light(vec![Part::Polygon(turn(&double, 90.0))])],
        },
        Cursor {
            names: &[
                "nwse-resize",
                "nw-resize",
                "se-resize",
                "top_left_corner",
                "bottom_right_corner",
                "size_fdiag",
            ],
            hot: (12.0, 12.0),
            layers: vec![light(vec![Part::Polygon(turn(&double, 45.0))])],
        },
        Cursor {
            names: &[
                "nesw-resize",
                "ne-resize",
                "sw-resize",
                "top_right_corner",
                "bottom_left_corner",
                "size_bdiag",
            ],
            hot: (12.0, 12.0),
            layers: vec![light(vec![Part::Polygon(turn(&double, -45.0))])],
        },
        Cursor {
            names: &["move", "fleur", "all-scroll", "size_all"],
            hot: (12.0, 12.0),
            layers: vec![light(vec![
                Part::Polygon(double.clone()),
                Part::Polygon(turn(&double, 90.0)),
            ])],
        },
        Cursor {
            names: &["crosshair", "cross", "tcross", "cell"],
            hot: (12.0, 12.0),
            layers: vec![light(vec![
                bar((11.4, 2.5), (12.6, 21.5)),
                bar((2.5, 11.4), (21.5, 12.6)),
            ])],
        },
        Cursor {
            names: &[
                "not-allowed",
                "no-drop",
                "forbidden",
                "crossed_circle",
                "dnd-no-drop",
            ],
            hot: (12.0, 12.0),
            layers: vec![Layer {
                parts: vec![Part::Ring((12.0, 12.0), 9.0, 6.8), Part::Polygon(slash)],
                fill: RED,
                line: WHITE,
            }],
        },
        Cursor {
            names: &["wait", "watch"],
            hot: (12.0, 12.0),
            layers: vec![Layer {
                parts: vec![Part::Ring((12.0, 12.0), 8.5, 5.8)],
                fill: BLUE,
                line: WHITE,
            }],
        },
        Cursor {
            names: &["progress", "left_ptr_watch", "half-busy"],
            hot: (1.5, 1.5),
            layers: vec![
                light(vec![Part::Polygon(shift(&arrow, (0.0, 0.0), 0.85))]),
                Layer {
                    parts: vec![Part::Ring((17.5, 17.0), 4.8, 3.0)],
                    fill: BLUE,
                    line: WHITE,
                },
            ],
        },
    ]
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn arrow_is_white_inside_and_clear_outside() {
        let pixels = draw_arrow(24);
        let at = |x: usize, y: usize| &pixels[(y * 24 + x) * 4..(y * 24 + x) * 4 + 4];
        assert_eq!(at(4, 8), [255, 255, 255, 255]);
        assert_eq!(at(20, 3), [0, 0, 0, 0]);
    }

    #[test]
    fn files_list_every_size() {
        let cursor = &set()[0];
        let bytes = file(cursor);
        assert_eq!(&bytes[..4], b"Xcur");
        assert_eq!(u32::from_le_bytes(bytes[12..16].try_into().unwrap()), 4);
        let total: u32 = SIZES.iter().map(|s| 36 + s * s * 4).sum();
        assert_eq!(bytes.len() as u32, 16 + 12 * 4 + total);
    }

    #[test]
    fn names_do_not_repeat() {
        let mut names: Vec<&str> = set().iter().flat_map(|c| c.names.iter().copied()).collect();
        let count = names.len();
        names.sort();
        names.dedup();
        assert_eq!(names.len(), count);
    }
}
