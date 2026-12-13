pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var counts: ({})
    property var recent: []
    readonly property string dir: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/igris"

    function record(id) {
        const next = Object.assign({}, counts);
        next[id] = (next[id] ?? 0) + 1;
        counts = next;
        file.setText(JSON.stringify(next));
        recent = [{ id, at: Date.now() }].concat(recent.filter(r => r.id !== id)).slice(0, 12);
        history.setText(JSON.stringify(recent));
    }

    FileView {
        id: history

        path: root.dir + "/recent.json"
        printErrors: false
        atomicWrites: true
        onLoaded: {
            try {
                root.recent = JSON.parse(text()) ?? [];
            } catch (e) {
                root.recent = [];
            }
        }
    }

    FileView {
        id: file

        path: root.dir + "/launches.json"
        printErrors: false
        atomicWrites: true
        onLoaded: {
            try {
                root.counts = JSON.parse(text()) ?? {};
            } catch (e) {
                root.counts = {};
            }
        }
    }
}
