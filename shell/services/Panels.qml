pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string open: ""
    property bool browsing: false
    property bool locked: false
    property var minimized: ({})

    function minimize(name, state) {
        const next = Object.assign({}, minimized);
        next[name] = state;
        minimized = next;
        close();
    }

    function take(name) {
        const state = minimized[name];
        if (state) {
            const next = Object.assign({}, minimized);
            delete next[name];
            minimized = next;
        }
        return state;
    }
    property string query: ""
    property real at: 0
    property var target: null
    property var routes: ({})
    property string page: ""
    property bool seeking: false
    property bool searchActive: false
    signal showStart()

    function start() {
        if (locked)
            return;
        if (open === "launcher" && searchActive) {
            showStart();
            return;
        }
        toggle("launcher");
    }
    property int sessionIndex: 0

    function confirmSession(index) {
        if (locked)
            return;
        sessionIndex = index;
        open = "session";
    }

    function links(position, taskbar) {
        if (locked)
            return;
        const next = taskbar ? "taskbar" : null;
        const same = open === "winx" && target === next;
        target = next;
        at = position;
        open = same ? "" : "winx";
    }

    function toggle(name) {
        if (locked)
            return;
        open = open === name ? "" : name;
    }

    function close() {
        open = "";
    }

    function selectProfile(name) {
        if (locked)
            return;
        close();
        if (name === "terminal")
            Quickshell.execDetached(["swaymsg", "exec", "~/.local/bin/igris style terminal"]);
        else
            Quickshell.execDetached(["igris", "style", name]);
    }

    function settings(name) {
        if (locked)
            return;
        page = name;
        if (open !== "properties")
            open = "preferences";
    }

    function search(text) {
        if (locked)
            return;
        if (routes[text]) {
            open = routes[text];
            return;
        }
        query = text;
        open = "launcher";
    }

    function seek() {
        if (locked)
            return;
        if (open === "launcher" && searchActive) {
            close();
            return;
        }
        query = "";
        seeking = true;
        open = "launcher";
    }

    IpcHandler {
        target: "panel"

        function seek(): void {
            root.seek();
        }

        function toggle(name: string): void {
            if (name === "winx")
                root.links(0, false);
            else
                root.toggle(name);
        }

        function quit(): void {
            if (root.locked)
                return;
            if (root.open)
                root.close();
            else
                Quickshell.execDetached(["igris", "desktop", "quit"]);
        }

        function close(): void {
            root.close();
        }

        function settings(name: string): void {
            root.settings(name);
        }

        function search(text: string): void {
            root.search(text);
        }
    }
}
