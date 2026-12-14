pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

Singleton {
    id: root

    readonly property string dir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/igris-thumbs"
    property int stamp: 0
    property var ready: []

    Component.onCompleted: refresh()

    function refresh() {
        if (Theme.fluent || Theme.gnome)
            grab.running = true;
    }

    function url(id) {
        return ready.includes(id) ? "file://" + dir + "/" + id + ".jpg?" + stamp : "";
    }

    Process {
        id: grab

        command: ["igris", "thumbs", root.dir, "480"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.ready = JSON.parse(text);
                    root.stamp++;
                } catch (e) {}
            }
        }
    }

    Connections {
        target: Panels

        function onOpenChanged() {
            if (Panels.open === "taskview" || Panels.open === "switcher")
                root.refresh();
        }
    }
}
