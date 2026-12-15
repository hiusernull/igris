use crate::json::{self, Value};
use crate::snap::Rect;
use crate::sway;

pub struct Window {
    pub id: i64,
    pub app: String,
    pub title: String,
    pub workspace: String,
    pub number: i64,
    pub output: String,
    pub focused: bool,
    pub floating: bool,
    pub minimized: bool,
    restore_tiled: bool,
    pub decoration: i64,
    visible: bool,
    fullscreen: bool,
    maximized: Option<Restore>,
    pub rect: Rect,
}

// Keep one reader for the shell. Sway has no window event for mouse resizes.
// Ignore unchanged snapshots, except when the switcher requests a fresh list.
pub fn run(stream: bool) -> Result<(), String> {
    use std::io::BufRead;
    let mut raw = sway::tree()?;
    print_list(&raw)?;
    if stream {
        for request in std::io::stdin().lock().lines() {
            let request = request.map_err(|e| e.to_string())?;
            let next = sway::tree()?;
            if request == "refresh" || next != raw {
                print_list(&next)?;
                raw = next;
            }
        }
    }
    Ok(())
}

fn print_list(raw: &str) -> Result<(), String> {
    let tree = json::parse(raw).ok_or("sway: unreadable tree")?;
    let list = collect(&tree);
    let body: Vec<String> = list
        .iter()
        .map(|w| {
            format!(
                "{{\"id\":{},\"app\":{},\"title\":{},\"workspace\":{},\"number\":{},\"output\":{},\"focused\":{},\"floating\":{},\"minimized\":{},\"visible\":{},\"fullscreen\":{},\"maximized\":{},\"decoration\":{},\"x\":{},\"y\":{},\"width\":{},\"height\":{}}}",
                w.id,
                json::quote(&w.app),
                json::quote(&w.title),
                json::quote(&w.workspace),
                w.number,
                json::quote(&w.output),
                w.focused,
                w.floating,
                w.minimized,
                w.visible, w.fullscreen, w.maximized.is_some(), w.decoration,
                w.rect.x,
                w.rect.y,
                w.rect.width,
                w.rect.height
            )
        })
        .collect();
    println!("[{}]", body.join(","));
    Ok(())
}

pub fn collect(tree: &Value) -> Vec<Window> {
    let mut out = Vec::new();
    for output in tree.list("nodes") {
        let name = output.str("name");
        let hidden = name == "__i3";
        for space in output.list("nodes") {
            if space.str("type") != "workspace" {
                continue;
            }
            let place = |node: &Value, floating: bool, out: &mut Vec<Window>| {
                leaves(node, &mut |leaf| {
                    let app = match leaf.str("app_id") {
                        "" => leaf
                            .get("window_properties")
                            .map(|p| p.str("class").to_string())
                            .unwrap_or_default(),
                        id => id.to_string(),
                    };
                    let id = leaf.num("id") as i64;
                    out.push(Window {
                        id,
                        visible: leaf.flag("visible"),
                        fullscreen: leaf.num("fullscreen_mode") != 0.0,
                        decoration: leaf.get("deco_rect").map_or(0, |r| r.num("height") as i64),
                        maximized: leaf
                            .list("marks")
                            .iter()
                            .find_map(|m| Restore::parse(id, m)),
                        restore_tiled: leaf.list("marks").contains(&Value::Str(tile_mark(id))),
                        app,
                        title: leaf.str("name").to_string(),
                        workspace: space.str("name").to_string(),
                        number: space.num("num") as i64,
                        output: name.to_string(),
                        focused: leaf.flag("focused"),
                        floating,
                        minimized: hidden,
                        rect: leaf
                            .get("rect")
                            .map(|r| Rect {
                                x: r.num("x") as i64,
                                y: r.num("y") as i64,
                                width: r.num("width") as i64,
                                height: r.num("height") as i64,
                            })
                            .unwrap_or(Rect {
                                x: 0,
                                y: 0,
                                width: 0,
                                height: 0,
                            }),
                    });
                });
            };
            for node in space.list("nodes") {
                place(node, false, &mut out);
            }
            for node in space.list("floating_nodes") {
                place(node, true, &mut out);
            }
        }
    }
    out
}

fn leaves(node: &Value, visit: &mut dyn FnMut(&Value)) {
    let children: Vec<&Value> = node
        .list("nodes")
        .iter()
        .chain(node.list("floating_nodes"))
        .collect();
    if children.is_empty() {
        if node.get("pid").is_some() {
            visit(node);
        }
        return;
    }
    for child in children {
        leaves(child, visit);
    }
}

// Sway moves every scratchpad window into the floating layer. Keep the prior
// layout on the container itself so shell restarts cannot lose it.
fn tile_mark(id: i64) -> String {
    format!("_igris_tiled_{id}")
}

#[derive(Debug, PartialEq)]
enum Restore {
    Tiled,
    Floating(Rect),
}

impl Restore {
    fn mark(&self, id: i64) -> String {
        let prefix = format!("_igris_max_{id}");
        match self {
            Self::Tiled => prefix,
            Self::Floating(r) => format!("{prefix}_{}_{}_{}_{}", r.x, r.y, r.width, r.height),
        }
    }

    fn parse(id: i64, value: &Value) -> Option<Self> {
        let Value::Str(mark) = value else { return None };
        let suffix = mark.strip_prefix(&format!("_igris_max_{id}"))?;
        if suffix.is_empty() {
            return Some(Self::Tiled);
        }
        let mut fields = suffix.strip_prefix('_')?.split('_');
        let rect = Rect {
            x: fields.next()?.parse().ok()?,
            y: fields.next()?.parse().ok()?,
            width: fields.next()?.parse().ok()?,
            height: fields.next()?.parse().ok()?,
        };
        (rect.width > 0 && rect.height > 0 && fields.next().is_none())
            .then_some(Self::Floating(rect))
    }

    fn command(&self) -> String {
        match self {
            Self::Tiled => "floating disable".into(),
            Self::Floating(r) => format!(
                "resize set {} px {} px, move absolute position {} px {} px",
                r.width, r.height, r.x, r.y
            ),
        }
    }
}

impl Window {
    pub fn minimize(&self) -> String {
        let mark = tile_mark(self.id);
        let remember = if !self.floating {
            format!("mark --add {mark}, ")
        } else if self.restore_tiled {
            format!("unmark {mark}, ")
        } else {
            String::new()
        };
        format!("[con_id={}] {remember}move scratchpad", self.id)
    }

    fn focus(&self) -> String {
        let mut cmd = format!("[con_id={}] ", self.id);
        if self.minimized {
            // Moving out of the scratchpad also ends its hide-on-focus-loss
            // behavior. Leave the compositor's floating geometry intact.
            cmd.push_str("move container to workspace current, ");
            if self.restore_tiled {
                cmd.push_str(&format!(
                    "floating disable, unmark {}, ",
                    tile_mark(self.id)
                ));
            }
        }
        cmd.push_str("focus");
        cmd
    }
}

pub fn dispatch(command: &str) -> Result<(), String> {
    if command.is_empty() {
        return Ok(());
    }
    let reply = sway::run(command)?;
    let Some(Value::Arr(results)) = json::parse(&reply) else {
        return Err("sway: invalid command response".into());
    };
    for result in results {
        if !result.flag("success") {
            return Err(format!("sway: {}", result.str("error")));
        }
    }
    Ok(())
}

pub fn control(args: &[String]) -> Result<(), String> {
    if let [action, enabled] = args
        && action == "animations"
        && matches!(enabled.as_str(), "on" | "off")
    {
        if sway::fx() {
            // Older SwayFX versions may not support native window animations.
            let _ = sway::run(if enabled == "on" {
                "animation_duration_ms 160"
            } else {
                "animation_duration_ms 0"
            });
        }
        return Ok(());
    }
    let usage = "usage: igris window minimize|restore|focus|resize|maximize [id]";
    let (action, id) = match args {
        [action] => (action.as_str(), None),
        [action, id] => (action.as_str(), Some(id.parse::<i64>().map_err(|_| usage)?)),
        _ => return Err(usage.into()),
    };
    if !matches!(
        action,
        "minimize" | "restore" | "focus" | "resize" | "maximize"
    ) {
        return Err(usage.into());
    }
    let all = list()?;
    let target = match id {
        Some(id) => all.iter().find(|w| w.id == id),
        None if action == "restore" => all.iter().rev().find(|w| w.minimized),
        None => all.iter().find(|w| w.focused),
    };
    let Some(w) = target else {
        return if id.is_none() {
            Ok(())
        } else {
            Err("no such window".into())
        };
    };
    match action {
        "minimize" if w.minimized => Ok(()),
        "minimize" => dispatch(&w.minimize()),
        "focus" | "restore" => dispatch(&w.focus()),
        "resize" => {
            let clear = if let Some(saved) = &w.maximized {
                format!("unmark {}, ", saved.mark(w.id))
            } else {
                String::new()
            };
            dispatch(&format!(
                "{}, {clear}fullscreen disable, floating enable",
                w.focus()
            ))
        }
        "maximize" => {
            if let Some(saved) = &w.maximized {
                return dispatch(&format!(
                    "{}, unmark {}, {}",
                    w.focus(),
                    saved.mark(w.id),
                    saved.command()
                ));
            }
            let saved = if w.floating && !w.restore_tiled {
                Restore::Floating(Rect {
                    x: w.rect.x,
                    y: w.rect.y - w.decoration,
                    width: w.rect.width,
                    height: w.rect.height + w.decoration,
                })
            } else {
                Restore::Tiled
            };
            let mark = saved.mark(w.id);
            let raw = json::parse(&sway::workspaces()?).ok_or("sway: bad workspace list")?;
            let Value::Arr(spaces) = raw else {
                return Err("sway: bad workspace list".into());
            };
            let space = spaces
                .iter()
                .find(|s| {
                    if w.minimized {
                        s.flag("focused")
                    } else {
                        s.str("name") == w.workspace
                    }
                })
                .and_then(|s| s.get("rect"))
                .ok_or("no workspace for window")?;
            let width = space.num("width") as i64;
            let height = space.num("height") as i64;
            let x = space.num("x") as i64;
            let y = space.num("y") as i64;
            dispatch(&format!(
                "{}, fullscreen disable, mark --add {mark}, floating enable, resize set {width} px {height} px, move absolute position {x} px {y} px",
                w.focus()
            ))
        }
        _ => Err(usage.into()),
    }
}

pub fn desktop(args: &[String]) -> Result<(), String> {
    let spaces = json::parse(&sway::workspaces()?).ok_or("sway: unreadable workspaces")?;
    let Value::Arr(spaces) = spaces else {
        return Err("sway: unreadable workspaces".into());
    };
    let focused = spaces.iter().find(|w| w.flag("focused"));
    let command = match args.first().map(String::as_str) {
        Some("show") => {
            if focused.is_some_and(|w| w.str("name") == "desktop") {
                "workspace back_and_forth".to_string()
            } else {
                "workspace desktop".to_string()
            }
        }
        Some("new") => {
            let next = spaces
                .iter()
                .map(|w| w.num("num") as i64)
                .max()
                .unwrap_or(0)
                .max(0)
                + 1;
            format!("workspace number {next}")
        }
        Some("close") => {
            "[workspace=__focused__] move container to workspace prev_on_output; workspace prev_on_output".to_string()
        }
        Some("restore") => return restore(),
        Some(action @ ("others" | "minimize")) => {
            let all = list()?;
            let Some(me) = all.iter().find(|w| w.focused) else {
                return Ok(());
            };
            let moves: Vec<String> = all
                .iter()
                .filter(|w| w.workspace == me.workspace && (action == "minimize" || w.id != me.id) && !w.minimized)
                .map(Window::minimize)
                .collect();
            if moves.is_empty() {
                return Ok(());
            }
            moves.join("; ")
        }
        Some("quit") => {
            if list()?.iter().any(|w| w.focused) {
                "kill".to_string()
            } else {
                std::process::Command::new("qs")
                    .args(["-c", "igris", "ipc", "call", "panel", "toggle", "session"])
                    .spawn()
                    .map_err(|e| format!("qs: {e}"))?;
                return Ok(());
            }
        }
        _ => return Err("usage: igris desktop show|new|close|minimize|restore|others|quit".into()),
    };
    sway::run(&command).map(|_| ())
}

pub fn list() -> Result<Vec<Window>, String> {
    let tree = json::parse(&sway::tree()?).ok_or("sway: unreadable tree")?;
    Ok(collect(&tree))
}

pub fn raise(args: &[String]) -> Result<(), String> {
    let [app, title] = args else {
        return Err("usage: igris raise <app id> <title>".into());
    };
    let all = list()?;
    let mut matches: Vec<&Window> = all
        .iter()
        .filter(|w| &w.app == app && &w.title == title)
        .collect();
    if matches.is_empty() {
        matches = all.iter().filter(|w| &w.app == app).collect();
    }
    let after = matches.iter().position(|w| w.focused).map_or(0, |i| i + 1);
    let found = matches
        .get(after % matches.len().max(1))
        .ok_or("no such window")?;
    dispatch(&found.focus())
}

pub fn restore() -> Result<(), String> {
    let commands: Vec<String> = list()?
        .iter()
        .filter(|w| w.minimized)
        .map(Window::focus)
        .collect();
    dispatch(&commands.join("; "))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lists_windows_per_workspace() {
        let tree = json::parse(
            r#"{"nodes": [
                {"name": "__i3", "nodes": [{"type": "workspace", "name": "__i3_scratch", "nodes": [], "floating_nodes": []}]},
                {"name": "eDP-1", "nodes": [
                    {"type": "workspace", "name": "2", "num": 2, "nodes": [
                        {"id": 9, "nodes": [
                            {"id": 10, "pid": 1, "app_id": "foot", "name": "shell", "focused": true, "nodes": []},
                            {"id": 11, "pid": 2, "app_id": null, "window_properties": {"class": "Burp"}, "name": "Burp", "nodes": []}
                        ]}
                    ], "floating_nodes": [
                        {"id": 12, "pid": 3, "app_id": "pavucontrol", "name": "Volume", "nodes": []}
                    ]}
                ]}
            ]}"#,
        )
        .unwrap();
        let list = collect(&tree);
        assert_eq!(list.len(), 3);
        assert!(list.iter().all(|w| !w.minimized));
        assert_eq!(list[0].app, "foot");
        assert!(list[0].focused);
        assert_eq!(list[1].app, "Burp");
        assert_eq!(list[2].workspace, "2");
        assert!(list[2].floating);
        assert_eq!(list[2].minimize(), "[con_id=12] move scratchpad");
        assert_eq!(
            list[0].minimize(),
            "[con_id=10] mark --add _igris_tiled_10, move scratchpad"
        );
    }

    #[test]
    fn only_previously_tiled_windows_return_to_tiling() {
        let tree = json::parse(r#"{"nodes":[{"name":"__i3","nodes":[{"type":"workspace","name":"__i3_scratch","floating_nodes":[
            {"id":8,"pid":1,"marks":["user","_igris_tiled_8"]},
            {"id":9,"pid":2,"marks":["other"]}
        ]}]}]}"#).unwrap();
        let list = collect(&tree);
        assert_eq!(
            list[0].focus(),
            "[con_id=8] move container to workspace current, floating disable, unmark _igris_tiled_8, focus"
        );
        assert_eq!(
            list[1].focus(),
            "[con_id=9] move container to workspace current, focus"
        );
    }

    #[test]
    fn maximize_state_is_numeric_and_scoped_to_each_container() {
        let state = Restore::Floating(Rect {
            x: -450,
            y: 78,
            width: 670,
            height: 480,
        });
        let mark = Value::Str(state.mark(42));
        assert_eq!(Restore::parse(4, &mark), None);
        assert_eq!(Restore::parse(42, &mark), Some(state));
        assert_eq!(
            Restore::parse(42, &Value::Str("_igris_max_42".into())),
            Some(Restore::Tiled)
        );
        for bad in [
            "_igris_max_42_0_0_0_5",
            "_igris_max_42_1_2_3_4_extra",
            "_igris_max_42_1_2_3_4; kill",
        ] {
            assert_eq!(Restore::parse(42, &Value::Str(bad.into())), None);
        }
    }
}
