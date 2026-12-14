pragma Singleton

import QtQuick
import QtCore as Core
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import qs.services
import "../../lib/luna.js" as Menu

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
    readonly property color task: "#3980f4"
    readonly property color taskHot: "#519bff"
    readonly property color taskDown: "#1744a7"
    readonly property var groups: Menu.groupTasks(ToplevelManager.toplevels.values, id => DesktopEntries.heuristicLookup(id))
    readonly property var defaults: {
        const apps = Search.apps.slice().sort((a, b) => a.name.localeCompare(b.name));
        const ids = [];
        for (const category of ["WebBrowser", "Email", "FileManager", "TerminalEmulator"]) {
            const app = apps.find(a => a.categories?.includes(category));
            if (app && !ids.includes(app.id))
                ids.push(app.id);
        }
        return ids.slice(0, 2);
    }
    property string key: ""
    property string title: ""
    property bool custom: false
    property var pinned: []
    readonly property string pinDir: (Quickshell.env("XDG_CONFIG_HOME") || (Quickshell.env("HOME") + "/.config")) + "/igris"
    readonly property string pinPath: pinDir + "/xp.json"

    function path(location) {
        return decodeURIComponent(Core.StandardPaths.writableLocation(location).toString().replace(/^file:\/\//, ""));
    }

    function place(key) {
        switch (key) {
        case "computer": return "/";
        case "documents": return path(Core.StandardPaths.DocumentsLocation);
        case "music": return path(Core.StandardPaths.MusicLocation);
        case "pictures": return path(Core.StandardPaths.PicturesLocation);
        default: return Places.home;
        }
    }

    function pin(id) {
        const list = (custom ? pinned : defaults).slice();
        const at = list.indexOf(id);
        if (at >= 0)
            list.splice(at, 1);
        else
            list.unshift(id);
        custom = true;
        pinned = list.slice(0, 6);
        mkdir.running = true;
    }

    function showDesktop() {
        Quickshell.execDetached(["igris", "desktop", "show"]);
    }

    FileView {
        id: pins

        path: root.pinPath
        atomicWrites: true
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

    Process {
        id: mkdir

        command: ["mkdir", "-p", root.pinDir]
        onExited: code => {
            if (code === 0)
                pins.setText(JSON.stringify({ pinned: root.pinned }) + "\n");
        }
    }
}
