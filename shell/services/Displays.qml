pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io

Singleton {
    id: root

    readonly property string topology: Quickshell.screens.map(s => s.name + ":" + s.width + "x" + s.height).join(",")
    onTopologyChanged: later.restart()
    property var list: []
    property var undo: []
    property int left: 0
    readonly property bool pending: undo.length > 0

    function refresh() {
        query.running = true;
    }

    function line(o) {
        if (!o.active)
            return `output ${o.name} disable`;
        const m = o.current_mode;
        if (!m)
            return `output ${o.name} enable`;
        const mode = m.refresh > 0 ? `${m.width}x${m.height}@${(m.refresh / 1000).toFixed(3)}Hz` : `${m.width}x${m.height}`;
        return `output ${o.name} mode ${mode} position ${o.rect.x} ${o.rect.y} scale ${o.scale} transform ${o.transform}`;
    }

    function set(name, change) {
        if (!list.some(o => o.name === name) || (change === "disable" && list.filter(o => o.active).length <= 1))
            return;
        if (!pending)
            undo = list.map(line);
        I3.dispatch(`output ${name} ${change}`);
        left = 15;
        countdown.restart();
        later.restart();
    }

    function keep() {
        undo = [];
        countdown.stop();
        Quickshell.execDetached(["igris", "outputs", "save"]);
    }

    function revert() {
        for (const l of undo)
            I3.dispatch(l);
        undo = [];
        countdown.stop();
        later.restart();
    }

    Timer {
        id: countdown

        interval: 1000
        repeat: true
        onTriggered: {
            root.left -= 1;
            if (root.left <= 0)
                root.revert();
        }
    }

    Timer {
        id: later

        interval: 300
        onTriggered: root.refresh()
    }

    Process {
        id: query

        command: ["swaymsg", "-r", "-t", "get_outputs"]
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
}
