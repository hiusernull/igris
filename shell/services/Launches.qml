pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var counts: ({})

    function record(id) {
        const next = Object.assign({}, counts);
        next[id] = (next[id] ?? 0) + 1;
        counts = next;
        file.setText(JSON.stringify(next));
    }

    FileView {
        id: file

        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/igris/launches.json"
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
