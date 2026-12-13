pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/emoji.js" as Data

Singleton {
    id: root

    property bool wanted: false
    property var list: []

    function copy(entry) {
        Quickshell.clipboardText = entry.emoji;
    }

    FileView {
        path: root.wanted ? "/usr/share/unicode/emoji/emoji-test.txt" : ""
        printErrors: false
        onLoaded: {
            root.list = Data.parse(text());
            path = "";
        }
    }
}
