pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string layout: "…"

    function refresh() {
        query.running = true;
    }

    function next() {
        Quickshell.execDetached(["swaymsg", "input type:keyboard xkb_switch_layout next"]);
        later.restart();
    }

    Timer {
        id: later

        interval: 200
        onTriggered: root.refresh()
    }

    Process {
        id: query

        command: ["swaymsg", "-r", "-t", "get_inputs"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const board = JSON.parse(text).find(i => i.type === "keyboard" && i.xkb_active_layout_name);
                    root.layout = board ? board.xkb_active_layout_name : "Unknown";
                } catch (e) {
                    root.layout = "Unknown";
                }
            }
        }
    }
}
