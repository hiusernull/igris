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
        decode.command = ["sh", "-c", "cliphist decode \"$1\" > \"$2\"", "sh", entry.id, file];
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

    function copy(entry) {
        Quickshell.execDetached(["sh", "-c", "cliphist decode \"$1\" | wl-copy", "sh", entry.id]);
    }

    function remove(entry) {
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" | cliphist delete", "sh", entry.line]);
        entries = entries.filter(e => e.id !== entry.id);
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
}
