use crate::sway;

#[derive(Debug, PartialEq)]
pub struct Rect {
    pub x: i64,
    pub y: i64,
    pub width: i64,
    pub height: i64,
}

pub fn run(args: &[String]) -> Result<(), String> {
    match args.first().map(String::as_str) {
        Some("tile") => return sway::run("floating disable").map(|_| ()),
        Some(side @ ("left" | "right" | "up" | "down")) => {
            let id = args.get(1).and_then(|a| a.parse().ok());
            return step(side, id);
        }
        _ => {}
    }
    let parts: Vec<f64> = args.iter().filter_map(|a| a.parse().ok()).collect();
    if parts.len() != 4 || parts.iter().any(|v| !(0.0..=1.0).contains(v)) {
        return Err(
            "usage: igris snap <x> <y> <width> <height> | tile | left | right | up | down".into(),
        );
    }
    let area = focused(&sway::workspaces()?).ok_or("no focused workspace")?;
    let zone = place(&area, parts[0], parts[1], parts[2], parts[3], 6);
    sway::run(&format!(
        "floating enable, resize set {} px {} px, move absolute position {} px {} px",
        zone.width, zone.height, zone.x, zone.y
    ))
    .map(|_| ())
}

pub fn place(area: &Rect, x: f64, y: f64, width: f64, height: f64, gap: i64) -> Rect {
    let left = area.x + (area.width as f64 * x).round() as i64;
    let top = area.y + (area.height as f64 * y).round() as i64;
    let right = area.x + (area.width as f64 * (x + width)).round() as i64;
    let bottom = area.y + (area.height as f64 * (y + height)).round() as i64;
    Rect {
        x: left + gap,
        y: top + gap,
        width: (right - left - gap * 2).max(1),
        height: (bottom - top - gap * 2).max(1),
    }
}

pub fn focused(json: &str) -> Option<Rect> {
    let flat: String = json.chars().filter(|c| !c.is_whitespace()).collect();
    let mut depth = 0;
    let mut start = 0;
    for (i, c) in flat.char_indices() {
        match c {
            '{' => {
                if depth == 0 {
                    start = i;
                }
                depth += 1;
            }
            '}' => {
                depth -= 1;
                if depth == 0 {
                    let item = &flat[start..=i];
                    if item.contains("\"focused\":true") {
                        return rect(item);
                    }
                }
            }
            _ => {}
        }
    }
    None
}

fn rect(item: &str) -> Option<Rect> {
    let body = &item[item.find("\"rect\":{")? + 8..];
    let body = &body[..body.find('}')?];
    let field = |name: &str| -> Option<i64> {
        let key = format!("\"{name}\":");
        let at = body.find(&key)? + key.len();
        body[at..].split([',', '}']).next()?.parse().ok()
    };
    Some(Rect {
        x: field("x")?,
        y: field("y")?,
        width: field("width")?,
        height: field("height")?,
    })
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Zone {
    Left,
    Right,
    TopLeft,
    TopRight,
    BottomLeft,
    BottomRight,
    Full,
}

pub enum Move {
    Snap(Zone),
    Tile,
    Minimize,
}

impl Zone {
    const ALL: [Zone; 7] = [
        Zone::Left,
        Zone::Right,
        Zone::TopLeft,
        Zone::TopRight,
        Zone::BottomLeft,
        Zone::BottomRight,
        Zone::Full,
    ];

    fn frac(self) -> (f64, f64, f64, f64) {
        match self {
            Zone::Left => (0.0, 0.0, 0.5, 1.0),
            Zone::Right => (0.5, 0.0, 0.5, 1.0),
            Zone::TopLeft => (0.0, 0.0, 0.5, 0.5),
            Zone::TopRight => (0.5, 0.0, 0.5, 0.5),
            Zone::BottomLeft => (0.0, 0.5, 0.5, 0.5),
            Zone::BottomRight => (0.5, 0.5, 0.5, 0.5),
            Zone::Full => (0.0, 0.0, 1.0, 1.0),
        }
    }
}

pub fn next(current: Option<Zone>, floating: bool, side: &str) -> Move {
    use Zone::*;
    match (side, current) {
        ("left", Some(Right)) | ("right", Some(Left)) => Move::Tile,
        ("left", Some(TopRight)) => Move::Snap(TopLeft),
        ("left", Some(BottomRight)) => Move::Snap(BottomLeft),
        ("right", Some(TopLeft)) => Move::Snap(TopRight),
        ("right", Some(BottomLeft)) => Move::Snap(BottomRight),
        ("left", _) => Move::Snap(Left),
        ("right", _) => Move::Snap(Right),
        ("up", Some(Left)) => Move::Snap(TopLeft),
        ("up", Some(Right)) => Move::Snap(TopRight),
        ("up", Some(BottomLeft)) => Move::Snap(Left),
        ("up", Some(BottomRight)) => Move::Snap(Right),
        ("up", _) => Move::Snap(Full),
        ("down", Some(Left)) => Move::Snap(BottomLeft),
        ("down", Some(Right)) => Move::Snap(BottomRight),
        ("down", Some(TopLeft)) => Move::Snap(Left),
        ("down", Some(TopRight)) => Move::Snap(Right),
        ("down", _) if floating => Move::Tile,
        _ => Move::Minimize,
    }
}

fn step(side: &str, id: Option<i64>) -> Result<(), String> {
    let area = focused(&sway::workspaces()?).ok_or("no focused workspace")?;
    let all = crate::windows::list()?;
    let window = match id {
        Some(id) => all.iter().find(|w| w.id == id),
        None => all.iter().find(|w| w.focused),
    }
    .ok_or("no focused window")?;
    let near = |a: &Rect, b: &Rect| {
        (a.x - b.x).abs() <= 4
            && (a.y - b.y).abs() <= 4
            && (a.width - b.width).abs() <= 4
            && (a.height - b.height).abs() <= 4
    };
    let current = if window.floating {
        Zone::ALL.into_iter().find(|z| {
            let (x, y, w, h) = z.frac();
            let mut expected = place(&area, x, y, w, h, 6);
            expected.y += window.decoration;
            expected.height -= window.decoration;
            near(&expected, &window.rect)
        })
    } else {
        None
    };
    let mut assist = false;
    let command = match next(current, window.floating, side) {
        Move::Snap(zone) => {
            assist = id.is_none()
                && matches!(zone, Zone::Left | Zone::Right)
                && all
                    .iter()
                    .any(|w| w.workspace == window.workspace && w.id != window.id && !w.minimized);
            let (x, y, w, h) = zone.frac();
            let r = place(&area, x, y, w, h, 6);
            format!(
                "floating enable, resize set {} px {} px, move absolute position {} px {} px",
                r.width, r.height, r.x, r.y
            )
        }
        Move::Tile => "floating disable".to_string(),
        Move::Minimize => return crate::windows::dispatch(&window.minimize()),
    };
    let command = match id {
        Some(id) => format!("[con_id={id}] focus, {command}"),
        None => command,
    };
    sway::run(&command)?;
    if assist {
        let _ = std::process::Command::new("qs")
            .args(["-c", "igris", "ipc", "call", "snap", "assist", side])
            .spawn();
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_the_focused_workspace() {
        let json = r#"[{"num": 1, "focused": false, "rect": {"x": 0, "y": 0, "width": 10, "height": 10}},
            {"num": 2, "focused": true, "rect": {"x": 1920, "y": 0, "width": 1536, "height": 816}}]"#;
        assert_eq!(
            focused(json),
            Some(Rect {
                x: 1920,
                y: 0,
                width: 1536,
                height: 816
            })
        );
    }

    #[test]
    fn halves_leave_a_gap() {
        let area = Rect {
            x: 0,
            y: 0,
            width: 1000,
            height: 800,
        };
        assert_eq!(
            place(&area, 0.5, 0.0, 0.5, 1.0, 6),
            Rect {
                x: 506,
                y: 6,
                width: 488,
                height: 788
            }
        );
    }

    #[test]
    fn arrows_walk_between_halves_quarters_and_tiles() {
        assert!(matches!(next(None, false, "left"), Move::Snap(Zone::Left)));
        assert!(matches!(
            next(Some(Zone::Left), true, "up"),
            Move::Snap(Zone::TopLeft)
        ));
        assert!(matches!(
            next(Some(Zone::TopLeft), true, "right"),
            Move::Snap(Zone::TopRight)
        ));
        assert!(matches!(next(Some(Zone::Right), true, "left"), Move::Tile));
        assert!(matches!(next(None, false, "up"), Move::Snap(Zone::Full)));
        assert!(matches!(next(Some(Zone::Full), true, "down"), Move::Tile));
        assert!(matches!(next(None, false, "down"), Move::Minimize));
    }
}
