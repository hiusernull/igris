use crate::json::{self, Value};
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
}

pub fn run() -> Result<(), String> {
    let tree = json::parse(&sway::tree()?).ok_or("sway: unreadable tree")?;
    let list = collect(&tree);
    let body: Vec<String> = list
        .iter()
        .map(|w| {
            format!(
                "{{\"id\":{},\"app\":{},\"title\":{},\"workspace\":{},\"number\":{},\"output\":{},\"focused\":{},\"floating\":{}}}",
                w.id,
                json::quote(&w.app),
                json::quote(&w.title),
                json::quote(&w.workspace),
                w.number,
                json::quote(&w.output),
                w.focused,
                w.floating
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
        if name == "__i3" {
            continue;
        }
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
        assert_eq!(list[0].app, "foot");
        assert!(list[0].focused);
        assert_eq!(list[1].app, "Burp");
        assert_eq!(list[2].workspace, "2");
        assert!(list[2].floating);
    }
}
