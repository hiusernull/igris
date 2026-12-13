pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string open: ""
    property bool locked: false
    property string query: ""
    property real at: 0
    property var target: null

    function toggle(name) {
        if (locked)
            return;
        open = open === name ? "" : name;
    }

    function close() {
        open = "";
    }

    function search(text) {
        if (locked)
            return;
        query = text;
        open = "launcher";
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
            root.search(text);
        }
    }
}
