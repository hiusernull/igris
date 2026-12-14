pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var entries: []
    property string shown: ""
    property int stamp: 0
    property var pending: null
    property var pins: []
    property bool history: true
    readonly property string state: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/igris"
    readonly property string file: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/igris-clip"
    readonly property string preview: shown ? "file://" + file + "?" + stamp : ""

    function show(entry) {
        if (!entry?.image) {
            pending = null;
            shown = "";
            return;
        }
        if (entry.id === shown)
            return;
        if (decode.running) {
            pending = entry;
            return;
        }
        pending = null;
        decode.target = entry.id;
        decode.command = ["igris", "clip", "decode", entry.id, file];
        decode.running = true;
    }

    function refresh() {
        list.running = true;
    }

    function parse(line) {
        const tab = line.indexOf("\t");
        const text = tab < 0 ? line : line.slice(tab + 1);
        return {
            line,
            id: tab < 0 ? line : line.slice(0, tab),
            text,
            image: /^\[\[ binary data .* (png|jpe?g|webp|gif|bmp)/i.test(text)
        };
    }

    function copy(entry, send) {
        Quickshell.execDetached(["igris", "clip", "copy", entry.id].concat(send ? ["--send"] : []));
    }

    function remove(entry) {
        Quickshell.execDetached(["igris", "clip", "delete", entry.line]);
        entries = entries.filter(e => e.id !== entry.id);
    }

    function pin(entry) {
        Quickshell.execDetached(["igris", "clip", "pin", entry.id]);
        again.restart();
    }

    function unpin(index) {
        Quickshell.execDetached(["igris", "clip", "unpin", String(index)]);
        again.restart();
    }

    function paste(index, send) {
        Quickshell.execDetached(["igris", "clip", "paste", String(index)].concat(send ? ["--send"] : []));
    }

    function record(on) {
        history = on;
        Quickshell.execDetached(["igris", "clip", "history", on ? "on" : "off"]);
    }

    function wipe() {
        Quickshell.execDetached(["cliphist", "wipe"]);
        entries = [];
        shown = "";
    }

    Process {
        id: decode

        property string target: ""

        onExited: code => {
            if (code === 0) {
                root.shown = target;
                root.stamp++;
            }
            if (root.pending)
                Qt.callLater(() => root.show(root.pending));
        }
    }

    Process {
        id: list

        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").filter(l => l.length > 0).slice(0, 200).map(root.parse)
        }
    }

    Process {
        running: true
        command: ["igris", "clip", "history"]
        stdout: StdioCollector {
            onStreamFinished: root.history = text.trim() !== "off"
        }
    }

    Timer {
        id: again

        interval: 400
        onTriggered: pinned.reload()
    }

    FileView {
        id: pinned

        path: root.state + "/pins.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const list = JSON.parse(text());
                root.pins = Array.isArray(list) ? list : [];
            } catch (e) {
                root.pins = [];
            }
        }
        onLoadFailed: root.pins = []
    }
}
