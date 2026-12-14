pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.services

Singleton {
    id: root

    readonly property string face: Theme.font.sans
    readonly property int text: Math.max(11, Math.round(11 * Theme.font.zoom))
    readonly property color blueTop: "#3f92f3"
    readonly property color blue: "#1668d4"
    readonly property color blueBottom: "#0a4eae"
    readonly property color blueEdge: "#0831d9"
    readonly property color ink: "#0a246a"
    readonly property color paper: "#ffffff"
    readonly property color pane: "#d3e5fa"
    readonly property color highlight: "#316ac5"
    readonly property color greenTop: "#8bdc62"
    readonly property color green: "#3e9e2e"
    readonly property color greenBottom: "#2a7a1e"
    readonly property color greenEdge: "#1c5c12"
    readonly property color task: "#2f74d0"
    readonly property color taskHot: "#4c97ea"
    readonly property color taskDown: "#163f86"
    readonly property color well: "#082f6b"
    property string intent: "turnoff"
    property string key: ""
    property string title: ""
    property bool custom: false
    property var pinned: []
    readonly property string pinDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/igris"
    readonly property string pinPath: pinDir + "/xp.json"

    function pin(id) {
        const list = (custom ? pinned : ["pcmanfm-qt", "foot", "brave-browser", "firefox", "org.mozilla.firefox"]).slice();
        const at = list.indexOf(id);
        if (at >= 0)
            list.splice(at, 1);
        else
            list.unshift(id);
        custom = true;
        pinned = list.slice(0, 8);
        mkdir.running = true;
    }

    function showDesktop() {
        if (Panels.open === "lunashow")
            Panels.open = "";
        reveal.command = ["igris", "desktop", "show"];
        reveal.running = true;
    }

    function tasks() {
        const order = [];
        const byKey = {};
        for (const top of ToplevelManager.toplevels.values) {
            const entry = DesktopEntries.heuristicLookup(top.appId);
            const id = entry && entry.id ? entry.id : (top.appId || top.title || "window");
            if (!byKey[id]) {
                byKey[id] = {
                    key: id,
                    entry,
                    name: entry && entry.name ? entry.name : (top.appId || "Window"),
                    windows: []
                };
                order.push(byKey[id]);
            }
            byKey[id].windows.push(top);
        }
        return order;
    }

    FileView {
        id: pins

        path: root.pinPath
        printErrors: false
        onLoaded: {
            try {
                const data = JSON.parse(text());
                root.pinned = Array.isArray(data.pinned) ? data.pinned : [];
                root.custom = true;
            } catch (e) {
                root.custom = false;
            }
        }
        onLoadFailed: root.custom = false
    }

    Connections {
        target: Panels

        function onOpenChanged() {
            if (Panels.open === "lunashow")
                root.showDesktop();
        }
    }

    Process {
        id: reveal
    }

    Process {
        id: mkdir

        command: ["mkdir", "-p", root.pinDir]
        onExited: code => {
            if (code === 0)
                pins.setText(JSON.stringify({ pinned: root.pinned }) + "\n");
        }
    }
}
