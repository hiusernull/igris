import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme
import "../../lib/winlayout.js" as Layout

Item {
    id: root

    required property var controller
    required property string term
    property var files: []
    readonly property string mode: Search.mode(term)
    readonly property string answer: Search.answer(term)
    readonly property var current: results[list.currentIndex]?.entry ?? null
    readonly property var results: {
        if (!term)
            return [];
        if (answer)
            return [{ name: answer, glyph: "calculate", detail: "Copy result" }];
        if (mode === "web" || mode === "run")
            return Search.rest(term) ? [{ name: Search.rest(term), glyph: mode === "web" ? "public" : "terminal", detail: mode === "web" ? "Search the web" : "Run command" }] : [];
        const hits = Search.find(term, 8).map(entry => ({
            entry, page: entry.id === "igris-themes" ? "themes" : "", name: entry.name, glyph: entry.glyph, emoji: entry.emoji,
            detail: entry.emoji ? "Copy emoji" : entry.glyph ? "Action" : "Application"
        }));
        if (mode !== "apps")
            return hits;
        const settings = Layout.settingsMatches(term, Search.pages.filter(p => p.key !== "system" && p.key !== "gaming"), Search.options);
        const windows = Windows.list.filter(w => (w.title || "").toLowerCase().includes(term.toLowerCase())).map(w => ({
            window: w.id, name: w.title, detail: "Window · " + w.workspace, icon: Windows.entry(w)?.icon || w.app
        }));
        return hits.concat(windows, settings.slice(0, 4).map(p => ({ name: p.name, glyph: p.icon, page: p.key, detail: "Settings" })), files);
    }

    function choose() {
        const row = results[list.currentIndex];
        if (row?.page)
            Panels.settings(row.page);
        else if (row?.path) {
            Quickshell.execDetached(["xdg-open", row.path]);
            Panels.close();
        } else if (row?.window) {
            Windows.focus(row.window);
            Panels.close();
        } else if (row)
            Search.accept(term, row.entry);
    }

    function move(by) {
        list.currentIndex = Math.max(0, Math.min(results.length - 1, list.currentIndex + by));
    }

    onTermChanged: {
        list.currentIndex = 0;
        delay.stop();
        scan.running = false;
        files = [];
        if (Search.mode(term) === "apps" && !Search.answer(term) && term.length >= 2)
            delay.restart();
    }

    Timer {
        id: delay
        interval: 180
        onTriggered: {
            scan.command = ["igris", "files", root.term, "6"];
            scan.running = true;
        }
    }

    Process {
        id: scan
        stdout: StdioCollector {
            onStreamFinished: {
                if (scan.command[2] !== root.term)
                    return;
                root.files = text.split("\n").filter(l => l.includes("\t")).map(l => {
                    const path = l.slice(l.indexOf("\t") + 1);
                    const last = path.lastIndexOf("/");
                    return { path, name: path.slice(last + 1), detail: path.slice(0, last).replace(Settings.home, "~"), glyph: l[0] === "d" ? "folder" : "description" };
                });
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: !root.results.length
        text: delay.running || scan.running ? "Searching…" : "No results"
        color: "#d6d6da"
        font.family: Theme.font.sans
        font.pixelSize: Theme.font.body + 4
        font.bold: true
    }

    ListView {
        id: list

        anchors.fill: parent
        clip: true
        spacing: 5
        boundsBehavior: Flickable.StopAtBounds
        model: root.results
        highlightMoveDuration: 90
        delegate: Rectangle {
            id: row

            required property int index
            required property var modelData
            width: list.width
            height: Math.max(62, Theme.font.body * 2 + 32)
            radius: 15
            color: ListView.isCurrentItem && !root.controller.inDash ? "#4d4d52" : mouseArea.containsMouse ? "#444448" : "#343438"
            border.color: ListView.isCurrentItem && !root.controller.inDash ? "#72727a" : "transparent"

            Item {
                width: 66
                height: parent.height

                Icon {
                    anchors.centerIn: parent
                    visible: !!row.modelData.glyph
                    name: row.modelData.glyph || ""
                    size: 28
                    color: "white"
                }
                Text {
                    anchors.centerIn: parent
                    text: row.modelData.emoji || ""
                    font.pixelSize: 28
                    color: "white"
                }
                IconImage {
                    anchors.centerIn: parent
                    visible: !row.modelData.glyph && !row.modelData.emoji
                    implicitSize: 38
                    source: visible ? Quickshell.iconPath(row.modelData.icon || row.modelData.entry?.icon || "", "application-x-executable") : ""
                }
            }

            Column {
                x: 66
                width: parent.width - 88
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    width: parent.width
                    text: row.modelData.name
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.body + 1
                    font.bold: true
                    color: "white"
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    text: row.modelData.detail
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.body - 1
                    color: "#c7c7ce"
                    textFormat: Text.PlainText
                    elide: Text.ElideMiddle
                }
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    list.currentIndex = row.index;
                    if (mouse.button === Qt.RightButton)
                        root.controller.menu(root.current, mapToItem(root.controller, mouse.x, mouse.y));
                    else
                        root.choose();
                }
            }
        }
    }
}
