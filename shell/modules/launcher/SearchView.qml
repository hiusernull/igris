import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import "../../lib/fuzzy.js" as Fuzzy

Item {
    id: root

    property string text: ""
    property string tab: "All"
    property int pick: 0
    property var found: []
    readonly property var tabs: ["All", "Apps", "Documents", "Settings", "Folders", "Web"]
    readonly property var apps: Fuzzy.rank(text, Search.builtin.concat(Search.apps), 12, Launches.counts).map(entry => ({
                kind: "app",
                name: entry.name,
                detail: "App",
                entry
            }))
    readonly property var settings: {
        const q = text.toLowerCase();
        const named = list => list.filter(o => o.name.toLowerCase().includes(q));
        const worded = list => list.filter(o => !o.name.toLowerCase().includes(q) && (o.name + " " + o.words).toLowerCase().includes(q));
        const page = path => Search.pages.find(p => p.key === path.split("/")[0])?.name ?? "Settings";
        const option = o => ({
                kind: "setting",
                name: o.name,
                detail: "Settings › " + page(o.path),
                glyph: o.icon,
                key: o.path
            });
        const section = p => ({
                kind: "setting",
                name: p.name,
                detail: "System settings",
                glyph: p.icon,
                key: p.key
            });
        return named(Search.options).map(option).concat(named(Search.pages).map(section), worded(Search.options).map(option), worded(Search.pages).map(section)).slice(0, 8);
    }
    readonly property var documents: found.filter(f => f.kind === "file")
    readonly property var folders: found.filter(f => f.kind === "folder")
    readonly property var web: [{
            kind: "web",
            name: text,
            detail: "See web results",
            glyph: "travel_explore"
        }]
    readonly property var groups: {
        if (tab === "Apps")
            return [["Apps", apps]];
        if (tab === "Documents")
            return [["Documents", documents]];
        if (tab === "Settings")
            return [["Settings", settings]];
        if (tab === "Folders")
            return [["Folders", folders]];
        if (tab === "Web")
            return [["Search the web", web]];
        const q = text.toLowerCase();
        const best = [apps[0], settings[0], documents[0], folders[0]].find(x => x && x.name.toLowerCase().includes(q)) ?? apps[0] ?? settings[0] ?? documents[0] ?? folders[0];
        const skip = item => item !== best;
        return [["Best match", best ? [best] : []], ["Apps", apps.filter(skip).slice(0, 4)], ["Settings", settings.filter(skip).slice(0, 3)], ["Documents", documents.filter(skip).slice(0, 4)], ["Folders", folders.filter(skip).slice(0, 3)], ["Search the web", web]];
    }
    readonly property var items: groups.reduce((all, g) => all.concat(g[1]), [])
    readonly property var current: items[Math.min(pick, items.length - 1)] ?? null

    function move(step) {
        pick = Math.max(0, Math.min(items.length - 1, pick + step));
    }

    function next() {
        tab = tabs[(tabs.indexOf(tab) + 1) % tabs.length];
        pick = 0;
    }

    function activate(item) {
        const it = item ?? current;
        if (!it)
            return;
        const said = text.trim();
        if (said)
            Settings.recentSearches = [said].concat(Settings.recentSearches.filter(t => t.toLowerCase() !== said.toLowerCase())).slice(0, 8);
        if (it.kind === "app") {
            Search.launch(it.entry);
        } else if (it.kind === "setting") {
            Panels.settings(it.key);
        } else if (it.kind === "web") {
            Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(text));
            Panels.close();
        } else {
            Qt.openUrlExternally("file://" + it.path);
            Panels.close();
        }
    }

    function actions(it) {
        if (!it)
            return [];
        if (it.kind === "app" && !it.entry.glyph) {
            const id = it.entry.id;
            return [["open_in_new", "Open", () => activate(it)], ["folder_open", "Open file location", () => {
                        Panels.close();
                        Quickshell.execDetached(["igris", "locate", id]);
                    }], ["keep", Settings.pinned.includes(id) ? "Unpin from Start" : "Pin to Start", () => Settings.pinned = Settings.pinned.includes(id) ? Settings.pinned.filter(p => p !== id) : Settings.pinned.concat([id])], ["push_pin", Settings.taskbar.includes(id) ? "Unpin from taskbar" : "Pin to taskbar", () => Settings.taskbar = Settings.taskbar.includes(id) ? Settings.taskbar.filter(p => p !== id) : Settings.taskbar.concat([id])], ["delete", "Uninstall", () => {
                        Panels.close();
                        Quickshell.execDetached(["igris", "remove", id]);
                    }]];
        }
        if (it.kind === "file")
            return [["open_in_new", "Open", () => activate(it)], ["folder_open", "Open file location", () => {
                        Qt.openUrlExternally("file://" + it.path.slice(0, it.path.lastIndexOf("/")));
                        Panels.close();
                    }], ["content_copy", "Copy path", () => Quickshell.clipboardText = it.path]];
        if (it.kind === "folder")
            return [["folder_open", "Open", () => activate(it)], ["content_copy", "Copy path", () => Quickshell.clipboardText = it.path]];
        if (it.kind === "web")
            return [["open_in_new", "Open results in browser", () => activate(it)]];
        return [["open_in_new", "Open", () => activate(it)]];
    }

    onTextChanged: {
        pick = 0;
        later.restart();
    }

    implicitHeight: 520

    Timer {
        id: later

        interval: 180
        onTriggered: {
            if (root.text.trim().length < 2) {
                root.found = [];
                return;
            }
            scan.running = false;
            scan.command = ["igris", "files", root.text.trim(), "30"];
            scan.running = true;
        }
    }

    Process {
        id: scan

        stdout: StdioCollector {
            onStreamFinished: root.found = text.split("\n").filter(l => l.includes("\t")).map(l => {
                const [kind, path] = l.split("\t");
                const home = Quickshell.env("HOME");
                const dir = path.slice(0, path.lastIndexOf("/"));
                return {
                    kind: kind === "d" ? "folder" : "file",
                    name: path.split("/").pop(),
                    detail: dir.startsWith(home) ? "~" + dir.slice(home.length) : dir,
                    glyph: kind === "d" ? "folder" : "description",
                    path
                };
            })
        }
    }

    Row {
        id: strip

        spacing: 2

        Repeater {
            model: root.tabs

            Rectangle {
                required property string modelData

                width: name.implicitWidth + 24
                height: 32
                radius: Theme.size.control
                color: tap.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                Label {
                    id: name

                    anchors.centerIn: parent
                    text: parent.modelData
                    font.weight: root.tab === parent.modelData ? Font.DemiBold : Font.Normal
                }

                Rectangle {
                    visible: root.tab === parent.modelData
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 16
                    height: 3
                    radius: 1.5
                    color: Theme.c.primary
                }

                MouseArea {
                    id: tap

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        root.tab = parent.modelData;
                        root.pick = 0;
                    }
                }
            }
        }
    }

    Flickable {
        id: list

        anchors.top: strip.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        width: parent.width * 0.52
        contentHeight: rows.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Column {
            id: rows

            width: list.width

            Repeater {
                model: root.groups.filter(g => g[1].length > 0)

                Column {
                    id: group

                    required property var modelData

                    width: rows.width

                    Label {
                        x: 8
                        height: 30
                        verticalAlignment: Text.AlignVCenter
                        text: group.modelData[0]
                        font.weight: Font.DemiBold
                    }

                    Repeater {
                        model: group.modelData[1]

                        Rectangle {
                            id: line

                            required property var modelData
                            readonly property bool chosen: root.current === modelData
                            readonly property bool large: group.modelData[0] === "Best match"

                            width: rows.width
                            height: large ? 64 : 40
                            radius: Theme.size.control
                            color: chosen ? Theme.alpha(Theme.c.onSurface, 0.08) : hover.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                            Rectangle {
                                visible: line.chosen
                                x: 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: 16
                                radius: 1.5
                                color: Theme.c.primary
                            }

                            IconImage {
                                id: art

                                visible: line.modelData.kind === "app" && !line.modelData.entry.glyph
                                x: 12
                                anchors.verticalCenter: parent.verticalCenter
                                implicitSize: line.large ? 36 : 22
                                asynchronous: true
                                source: visible ? Quickshell.iconPath(line.modelData.entry.icon, "application-x-executable") : ""
                            }

                            Icon {
                                visible: !art.visible
                                x: 12
                                width: art.implicitSize
                                anchors.verticalCenter: parent.verticalCenter
                                name: line.modelData.glyph ?? line.modelData.entry?.glyph ?? ""
                                size: line.large ? 30 : 20
                                color: line.modelData.kind === "folder" ? "#f2c811" : Theme.c.onSurface
                            }

                            Column {
                                anchors.left: parent.left
                                anchors.leftMargin: 24 + art.implicitSize
                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter

                                Label {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: line.modelData.name
                                    font.pixelSize: line.large ? Theme.font.title : Theme.font.body
                                }

                                Label {
                                    visible: line.large || line.modelData.kind !== "app" && line.modelData.kind !== "setting"
                                    width: parent.width
                                    elide: Text.ElideMiddle
                                    text: line.modelData.detail
                                    color: Theme.c.onSurfaceVariant
                                    font.pixelSize: Theme.font.small + 1
                                }
                            }

                            MouseArea {
                                id: hover

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.activate(line.modelData)
                                onEntered: root.pick = root.items.indexOf(line.modelData)
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: preview

        anchors.left: list.right
        anchors.leftMargin: 12
        anchors.right: parent.right
        anchors.top: list.top
        anchors.bottom: parent.bottom
        radius: Theme.size.overlay
        color: Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke
        visible: root.current !== null

        Column {
            id: card

            y: 28
            width: parent.width
            spacing: 6

            Item {
                width: parent.width
                height: 72

                IconImage {
                    id: big

                    visible: root.current?.kind === "app" && !root.current.entry.glyph
                    anchors.centerIn: parent
                    implicitSize: 64
                    asynchronous: true
                    source: visible ? Quickshell.iconPath(root.current.entry.icon, "application-x-executable") : ""
                }

                Icon {
                    visible: !big.visible
                    anchors.centerIn: parent
                    name: root.current?.glyph ?? root.current?.entry?.glyph ?? ""
                    size: 56
                    color: root.current?.kind === "folder" ? "#f2c811" : Theme.c.onSurface
                }
            }

            Label {
                width: parent.width - 32
                x: 16
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: root.current?.name ?? ""
                font.pixelSize: Theme.font.title + 2
                font.weight: Font.DemiBold
            }

            Label {
                width: parent.width - 32
                x: 16
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideMiddle
                text: root.current?.detail ?? ""
                color: Theme.c.onSurfaceVariant
            }
        }

        Rectangle {
            id: rule

            anchors.top: card.bottom
            anchors.topMargin: 20
            x: 16
            width: parent.width - 32
            height: 1
            color: Theme.stroke
        }

        Column {
            anchors.top: rule.bottom
            anchors.topMargin: 8
            x: 8
            width: parent.width - 16

            Repeater {
                model: root.actions(root.current)

                Entry {
                    required property var modelData

                    width: parent.width
                    implicitHeight: 36
                    icon: modelData[0]
                    title: modelData[1]
                    onClicked: modelData[2]()
                }
            }
        }
    }
}
