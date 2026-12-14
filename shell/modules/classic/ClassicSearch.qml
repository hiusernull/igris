import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

ClassicDialog {
    id: search
    readonly property bool files: Panels.open === "classicFiles"
    readonly property bool web: Panels.open === "classicWeb"
    readonly property string text: input.text.trim()
    readonly property string result: Search.answer(text)
    property var matches: []
    readonly property bool calculating: !files && !web && result !== ""
    readonly property var entries: files ? matches : web || calculating ? [] : Search.find(text, 80)
    readonly property bool canOpen: web ? !!text : files ? !scan.running && !!entries[list.currentIndex]
        : calculating || !!entries[list.currentIndex] || (["run", "web"].includes(Search.mode(text)) && !!Search.rest(text))
    property string status: ""

    title: files ? "Search for Files or Folders" : web ? "Search the Internet" : "Search"
    icon: "search"
    frameWidth: 510
    frameHeight: web ? 104 : 369

    function accept() {
        if (!canOpen)
            return;
        if (web) {
            if (text)
                Search.accept("?" + text, null);
            return;
        }
        const entry = entries[list.currentIndex];
        if (files) {
            if (entry) {
                Quickshell.execDetached(["xdg-open", entry.path]);
                Panels.close();
            }
        } else if (entry?.id === "igris-themes") {
            Panels.settings("themes");
        } else {
            Search.accept(text, entry);
        }
    }

    Component.onCompleted: {
        input.text = Panels.query;
        Panels.query = "";
        Panels.seeking = false;
    }
    onTextChanged: {
        list.currentIndex = 0;
        if (files) {
            scan.running = false;
            matches = [];
            status = text ? "Searching..." : "Type a name to search your personal folder.";
            debounce.restart();
        }
    }
    Timer {
        id: debounce
        interval: 220
        onTriggered: if (search.text) {
            scan.command = ["igris", "files", search.text, "80"];
            scan.running = true;
        }
    }
    Process {
        id: scan
        stdout: StdioCollector {
            onStreamFinished: {
                if (scan.command[2] !== search.text)
                    return;
                search.matches = text.split("\n").filter(s => s.includes("\t")).map(s => ({
                    name: s.slice(2).split("/").pop(), path: s.slice(2), folder: s.startsWith("d")
                }));
                search.status = search.matches.length ? "" : "No matches found.";
                list.currentIndex = 0;
            }
        }
        onExited: code => {
            if (code !== 0 && scan.command[2] === search.text)
                search.status = "Search failed.";
        }
    }
    ClassicIcon { x: 10; y: 10; size: 32; icon: "search" }
    ClassicText {
        x: 53
        y: 8
        text: search.files ? "Search for files or folders named:" : search.web ? "Search the Internet using DuckDuckGo:" : "Search for an application or type a calculation:"
    }
    Bevel {
        x: 53
        y: 27
        width: parent.width - x - 96
        height: 22
        sunken: true
        face: "white"
        TextInput {
            id: input
            focus: true
            anchors.verticalCenter: parent.verticalCenter
            x: 4
            width: parent.width - 8
            clip: true
            font.family: "Liberation Sans"
            font.pixelSize: 12
            color: "black"
            selectionColor: "#0a246a"
            selectedTextColor: "white"
            Keys.onUpPressed: list.decrementCurrentIndex()
            Keys.onDownPressed: list.incrementCurrentIndex()
            Keys.onReturnPressed: search.accept()
            Keys.onEnterPressed: search.accept()
        }
    }
    ClassicButton {
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 26
        text: search.web ? "Search" : search.calculating ? "Copy" : "Open"
        enabled: search.canOpen
        onClicked: search.accept()
    }
    Bevel {
        visible: !search.web
        x: 10
        y: 60
        width: parent.width - 20
        height: parent.height - y - 29
        sunken: true
        face: "white"

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: 2
            clip: true
            model: search.entries
            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                width: list.width
                height: 23
                color: ListView.isCurrentItem ? "#0a246a" : "white"
                ClassicIcon {
                    x: 4
                    y: 3
                    icon: search.files ? row.modelData.folder ? "folder" : "document" : "control"
                    app: !row.modelData.glyph && !search.files ? row.modelData.icon ?? "" : ""
                }
                ClassicText {
                    x: 26
                    height: parent.height
                    width: parent.width - x - 6
                    elide: Text.ElideMiddle
                    text: row.modelData.path || row.modelData.name
                    color: row.ListView.isCurrentItem ? "white" : "black"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: list.currentIndex = row.index
                    onDoubleClicked: search.accept()
                }
            }
        }
    }
    ClassicText {
        visible: !search.web
        x: 11
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 8
        text: search.files && !search.text ? "Type a name to search your personal folder." : search.status || (!search.files && search.result ? "Result: " + search.result : list.count + " object(s)")
    }
}
