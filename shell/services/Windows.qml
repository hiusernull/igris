pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io

Singleton {
    id: root

    property var list: []
    property var recent: []
    property int users: 0
    property int pick: 0
    readonly property var ordered: {
        const rank = id => {
            const at = recent.indexOf(id);
            return at < 0 ? 1e6 + id : at;
        };
        return list.slice().sort((a, b) => rank(a.id) - rank(b.id));
    }

    function refresh() {
        tree.running = true;
    }

    function on(workspace) {
        return list.filter(w => w.workspace === workspace);
    }

    function focus(id) {
        I3.dispatch(`[con_id=${id}] focus`);
    }

    function close(id) {
        I3.dispatch(`[con_id=${id}] kill`);
        refresh();
    }

    function send(id, workspace) {
        I3.dispatch(`[con_id=${id}] move container to workspace ${workspace}`);
        refresh();
    }

    function entry(window) {
        return DesktopEntries.heuristicLookup(window.app);
    }

    function cycle(step) {
        if (Panels.open !== "switcher") {
            refresh();
            pick = ordered.length > 1 ? (step > 0 ? 1 : ordered.length - 1) : 0;
            Panels.toggle("switcher");
            return;
        }
        const n = Math.max(1, ordered.length);
        pick = (pick + step + n) % n;
    }

    function commit() {
        const window = ordered[pick];
        Panels.close();
        if (window)
            focus(window.id);
    }

    onUsersChanged: if (users > 0)
        refresh()

    Process {
        id: tree

        command: ["igris", "windows"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.list = JSON.parse(text);
                } catch (e) {
                    root.list = [];
                }
            }
        }
    }

    Timer {
        id: settle

        interval: 120
        onTriggered: root.refresh()
    }

    I3IpcListener {
        subscriptions: ["window"]
        onIpcEvent: event => {
            const data = JSON.parse(event.data);
            const id = data.container?.id;
            if (data.change === "focus" && id !== undefined)
                root.recent = [id].concat(root.recent.filter(r => r !== id)).slice(0, 64);
            if (data.change === "close")
                root.recent = root.recent.filter(r => r !== id);
            if (root.users > 0 || Panels.open === "switcher")
                settle.restart();
        }
    }

    IpcHandler {
        target: "switcher"

        function next(): void {
            root.cycle(1);
        }

        function prev(): void {
            root.cycle(-1);
        }
    }
}
