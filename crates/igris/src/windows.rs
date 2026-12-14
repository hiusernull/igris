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
    pub rect: Rect,
}

pub fn run() -> Result<(), String> {
    let tree = json::parse(&sway::tree()?).ok_or("sway: unreadable tree")?;
    let list = collect(&tree);
    let body: Vec<String> = list
        .iter()
        .map(|w| {
            format!(
                "{{\"id\":{},\"app\":{},\"title\":{},\"workspace\":{},\"number\":{},\"output\":{},\"focused\":{},\"floating\":{},\"minimized\":{},\"x\":{},\"y\":{},\"width\":{},\"height\":{}}}",
                w.id,
                json::quote(&w.app),
                json::quote(&w.title),
                json::quote(&w.workspace),
                w.number,
                json::quote(&w.output),
                w.focused,
                w.floating,
                w.minimized,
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
                    out.push(Window {
                        id: leaf.num("id") as i64,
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
        Some("others") => {
            let all = list()?;
            let Some(me) = all.iter().find(|w| w.focused) else {
                return Ok(());
            };
            let moves: Vec<String> = all
                .iter()
                .filter(|w| w.workspace == me.workspace && w.id != me.id && !w.minimized)
                .map(|w| format!("[con_id={}] move scratchpad", w.id))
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
        _ => return Err("usage: igris desktop show|new|close|restore|others|quit".into()),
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
    let command = if found.minimized {
        format!(
            "[con_id={}] scratchpad show, floating disable, focus",
            found.id
        )
    } else {
        format!("[con_id={}] focus", found.id)
    };
    sway::run(&command).map(|_| ())
}

pub fn restore() -> Result<(), String> {
    let commands: Vec<String> = list()?
        .iter()
        .filter(|w| w.minimized)
        .map(|w| format!("[con_id={}] scratchpad show, floating disable", w.id))
        .collect();
    if commands.is_empty() {
        return Ok(());
    }
    sway::run(&commands.join("; ")).map(|_| ())
}
