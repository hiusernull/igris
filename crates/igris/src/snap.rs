use crate::sway;

#[derive(Debug, PartialEq)]
pub struct Rect {
    pub x: i64,
    pub y: i64,
    pub width: i64,
    pub height: i64,
}

pub fn run(args: &[String]) -> Result<(), String> {
    if args.first().map(String::as_str) == Some("tile") {
        return sway::run("floating disable").map(|_| ());
    }
    let parts: Vec<f64> = args.iter().filter_map(|a| a.parse().ok()).collect();
    if parts.len() != 4 || parts.iter().any(|v| !(0.0..=1.0).contains(v)) {
        return Err(
            "usage: igris snap <x> <y> <width> <height> | tile (fractions of the screen)".into(),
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
        body[at..]
            .split(|c: char| c == ',' || c == '}')
            .next()?
            .parse()
            .ok()
    };
    Some(Rect {
        x: field("x")?,
        y: field("y")?,
        width: field("width")?,
        height: field("height")?,
    })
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
}
