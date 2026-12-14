import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Overlay {
    name: "launcher"

    content: FocusScope {
        id: root

        focus: true
        property var files: []
        readonly property string term: input.text.trim()
        readonly property string mode: Search.mode(term)
        readonly property string answer: Search.answer(term)
        readonly property var results: {
            if (!term)
                return [];
            if (answer)
                return [{ name: answer, glyph: "calculate", detail: "Copy result" }];
            if (mode === "web" || mode === "run")
                return Search.rest(term) ? [{ name: Search.rest(term), glyph: mode === "web" ? "public" : "terminal", detail: mode === "web" ? "Search the web" : "Run command" }] : [];
            const matches = entry => mode !== "apps" || term.length < 3 || [entry.name, entry.genericName, entry.keywords, entry.comment].some(value => String(value ?? "").toLowerCase().includes(term.toLowerCase()));
            const hits = Search.find(term, 7).filter(matches).map(entry => ({
                entry, name: entry.name, glyph: entry.glyph, emoji: entry.emoji,
                detail: entry.emoji ? "Copy emoji" : entry.glyph ? "Action" : "Application"
            }));
            if (mode !== "apps")
                return hits;
            const settings = Search.pages.filter(p => !["system", "gaming"].includes(p.key) && p.name.toLowerCase().includes(term.toLowerCase())).slice(0, 3);
            return hits.concat(settings.map(p => ({ name: p.name, glyph: p.icon, page: p.key, detail: "System Settings" })), files);
        }

        function accept(row) {
            if (row?.page)
                Panels.settings(row.page);
            else if (row?.path) {
                Mac.reveal(row.path);
                Panels.close();
            } else if (row)
                Search.accept(term, row.entry);
        }

        onTermChanged: {
            list.currentIndex = 0;
            delay.stop();
            scan.running = false;
            files = [];
            if (mode === "apps" && !answer && term.length >= 2)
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

        Glass {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(648, parent.width - 16)
            height: 68 + (root.term ? list.height + 11 : 0)
            y: Math.min(parent.height * 0.2, Math.max(0, parent.height - height - 90))
            radius: 30
            tint: 0.93

            Icon {
                x: 20
                y: 19
                size: 30
                name: "search"
                color: Theme.c.onSurfaceVariant
            }

            TextInput {
                id: input
                x: 64
                height: 68
                width: parent.width - 128
                font.family: Theme.font.sans
                font.pixelSize: Math.round(24 * Theme.font.zoom)
                color: Theme.c.onSurface
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                focus: true
                selectByMouse: true
                Component.onCompleted: {
                    text = Panels.query;
                    Panels.query = "";
                    Panels.seeking = false;
                    forceActiveFocus();
                }
                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onUpPressed: list.decrementCurrentIndex()
                Keys.onReturnPressed: root.accept(root.results[Math.max(0, list.currentIndex)])
                Keys.onEnterPressed: root.accept(root.results[Math.max(0, list.currentIndex)])
                Keys.onEscapePressed: Panels.close()

                Label {
                    anchors.fill: parent
                    visible: !input.text && !input.preeditText
                    text: "Spotlight Search"
                    color: Theme.c.onSurfaceVariant
                    font: input.font
                }
            }

            Icon {
                anchors.right: parent.right
                anchors.rightMargin: 21
                y: 22
                size: 24
                name: input.text ? "cancel" : "apps"
                color: Theme.c.onSurfaceVariant
                MouseArea {
                    anchors.fill: parent
                    onClicked: input.text ? input.clear() : Panels.toggle("apps")
                }
            }

            ListView {
                id: list
                x: 11
                y: 68
                width: parent.width - 22
                height: Math.min(Math.max(48, root.height - 180), Math.max(count, 1) * 48, 336)
                model: root.results
                visible: !!root.term
                clip: true
                keyNavigationWraps: true
                boundsBehavior: Flickable.StopAtBounds

                Label {
                    anchors.centerIn: parent
                    visible: !list.count
                    text: delay.running || scan.running ? "Searching…" : "No results"
                }

                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool chosen: index === Math.max(0, list.currentIndex)
                    readonly property color ink: chosen ? "white" : Theme.c.onSurface
                    width: list.width
                    height: 48
                    radius: 17
                    color: chosen ? "#0873de" : "transparent"

                    IconImage {
                        x: 13
                        y: 9
                        implicitSize: 30
                        source: row.modelData.entry?.icon ? Quickshell.iconPath(row.modelData.entry.icon, "application-x-executable") : ""
                    }
                    Icon {
                        x: 15
                        y: 11
                        size: 26
                        name: row.modelData.glyph ?? ""
                        color: row.ink
                    }
                    Label {
                        x: 15
                        height: parent.height
                        text: row.modelData.emoji ?? ""
                        font.pixelSize: 22
                    }
                    Label {
                        x: 56
                        width: info.x - 64
                        height: parent.height
                        text: row.modelData.name
                        textFormat: Text.PlainText
                        color: row.ink
                        font.pixelSize: Theme.font.body + 2
                        font.weight: Font.Medium
                    }
                    Label {
                        id: info
                        anchors.right: parent.right
                        anchors.rightMargin: 17
                        width: Math.min(implicitWidth, parent.width * 0.35)
                        height: parent.height
                        text: row.modelData.detail
                        textFormat: Text.PlainText
                        elide: Text.ElideLeft
                        color: row.ink
                        opacity: 0.8
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: list.currentIndex = row.index
                        onClicked: root.accept(row.modelData)
                    }
                }
            }
        }
    }
}
