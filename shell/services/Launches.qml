pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var counts: ({})
    property var recent: []
    property var added: []
    property var seen: null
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

    function notice() {
        if (seen === null)
            return;
        const ids = DesktopEntries.applications.values.filter(a => !a.noDisplay).map(a => a.id);
        if (ids.length === 0)
            return;
        const first = seen.length === 0;
        const fresh = ids.filter(id => !seen.includes(id));
        const week = Date.now() - 7 * 86400000;
        const kept = added.filter(a => a.at > week && ids.includes(a.id) && !fresh.includes(a.id));
        if (fresh.length === 0 && kept.length === added.length)
            return;
        added = first ? [] : fresh.map(id => ({ id, at: Date.now() })).concat(kept).slice(0, 12);
        seen = seen.concat(fresh);
        known.setText(JSON.stringify({ seen, added }));
    }

    Connections {
        target: DesktopEntries.applications

        function onValuesChanged() {
            settle.restart();
        }
    }

    Timer {
        id: settle

        interval: 2000
        onTriggered: root.notice()
    }

    FileView {
        id: known

        path: root.dir + "/apps.json"
        printErrors: false
        atomicWrites: true
        onLoaded: {
            try {
                const data = JSON.parse(text());
                root.added = data.added ?? [];
                root.seen = data.seen ?? [];
            } catch (e) {
                root.seen = [];
            }
            settle.restart();
        }
        onLoadFailed: {
            root.seen = [];
            settle.restart();
        }
    }
}
