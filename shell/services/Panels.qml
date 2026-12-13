pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string open: ""
    property bool locked: false
    property string query: ""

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

        function search(text: string): void {
            if (root.locked)
                return;
            root.query = text;
            root.open = "launcher";
        }
    }
}
