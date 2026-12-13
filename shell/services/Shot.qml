pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs.theme
import qs.services

Singleton {
    id: root

    property int delay: 0
    property string last: ""
    property string mode: ""
    readonly property bool busy: capture.running || tree.running || wait.running

    function file() {
        return Settings.screenshots + "/shot-" + Qt.formatDateTime(new Date(), "yyyyMMdd-HHmmss") + ".png";
    }

    function take(kind) {
        if (busy)
            return;
        mode = kind;
        Panels.close();
        wait.interval = Math.max(Theme.anim.slow + 80, delay * 1000);
        wait.start();
    }

    function rects(node, out) {
        if (node.visible && node.pid && node.rect.width > 0)
            out.push(node.rect.x + "," + node.rect.y + " " + node.rect.width + "x" + node.rect.height + " " + (node.app_id || node.name || ""));
        for (const child of [...(node.nodes || []), ...(node.floating_nodes || [])])
            rects(child, out);
        return out;
    }

    function run(extra) {
        last = file();
        capture.command = ["igris", "shot", last, mode, extra];
        capture.running = true;
    }

    function edit() {
        if (last)
            Quickshell.execDetached(["swappy", "-f", last]);
    }

    Timer {
        id: wait

        onTriggered: {
            if (root.mode === "window")
                tree.running = true;
            else
                root.run(root.mode === "screen" ? I3.focusedMonitor?.name ?? "" : "");
        }
    }

    Process {
        id: tree

        command: ["swaymsg", "-t", "get_tree"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.run(root.rects(JSON.parse(text), []).join("\n"));
                } catch (e) {
                    console.warn("igris: cannot read sway tree", e);
                }
            }
        }
    }

    Process {
        id: capture

        onExited: code => {
            if (code !== 0)
                root.last = "";
        }
    }

    IpcHandler {
        target: "shot"

        function region(): void {
            root.take("region");
        }

        function window(): void {
            root.take("window");
        }

        function screen(): void {
            root.take("screen");
        }

        function edit(): void {
            root.edit();
        }
    }
}
