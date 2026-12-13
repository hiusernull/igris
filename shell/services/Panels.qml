pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string open: ""
    property bool locked: false

    function toggle(name) {
        if (locked)
            return;
        open = open === name ? "" : name;
    }

    function close() {
        open = "";
    }

    IpcHandler {
        target: "panel"

        function toggle(name: string): void {
            root.toggle(name);
        }

        function close(): void {
            root.close();
        }
    }
}
