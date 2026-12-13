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
    property var routes: ({})
    property string page: ""

    function toggle(name) {
        if (locked)
            return;
        open = open === name ? "" : name;
    }

    function close() {
        open = "";
    }

    function settings(name) {
        if (locked)
            return;
        page = name;
        open = "preferences";
    }

    function search(text) {
        if (locked)
            return;
        if (routes[text]) {
            open = routes[text];
            return;
        }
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

        function settings(name: string): void {
            root.settings(name);
        }

        function search(text: string): void {
            root.search(text);
        }
    }
}
