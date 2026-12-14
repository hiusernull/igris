import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "winx"
    when: Theme.fluent

    content: FocusScope {
        id: scope

        readonly property bool taskbar: Panels.target === "taskbar"
        readonly property var links: taskbar ? [
            ["Task Manager", "t", () => Panels.toggle("taskmgr"), "monitoring"],
            ["Taskbar settings", "s", () => Panels.settings("personalization/Taskbar"), "settings"]
        ] : [
            ["Installed apps", "f", () => Panels.settings("apps/Installed apps")],
            ["Power Options", "o", () => Panels.settings("power")],
            ["System", "y", () => Panels.settings("about")],
            ["Network Connections", "w", () => Panels.settings("network")],
            ["Storage", "k", () => Panels.settings("storage")],
            ["Terminal", "i", () => Quickshell.execDetached(["foot"])],
            ["Task Manager", "t", () => Panels.toggle("taskmgr")],
            ["Settings", "n", () => Panels.settings("home")],
            ["File Explorer", "e", () => Quickshell.execDetached(["xdg-open", Quickshell.env("HOME")])],
            ["Search", "s", () => Panels.seek()],
            ["Run", "r", () => Panels.toggle("run")],
            ["Shut down or sign out", "u"],
            ["Desktop", "d", () => Quickshell.execDetached(["igris", "desktop", "show"])]
        ]
        readonly property var actions: [
            ["Sign out", "i", () => Panels.confirmSession(2)],
            ["Sleep", "s", () => Panels.confirmSession(1)],
            ["Shut down", "u", () => Panels.confirmSession(4)],
            ["Restart", "r", () => Panels.confirmSession(3)]
        ]
        property bool power: false
        property int current: -1
        property int selected: -1
        readonly property int line: Math.min(32, Math.floor((height - 44) / 13))

        function activate(item) {
            if (!item[2]) {
                current = links.length - 2;
                power = !power;
                selected = power ? 0 : -1;
                return;
            }
            Panels.close();
            item[2]();
        }

        Connections {
            target: Panels
            function onOpenChanged() {
                scope.power = false;
                scope.current = -1;
            }
            function onTargetChanged() {
                scope.power = false;
                scope.current = -1;
            }
        }

        focus: true
        Keys.onPressed: event => {
            const rows = power ? actions : links;
            const index = power ? selected : current;
            if (event.key === Qt.Key_Down || event.key === Qt.Key_Up) {
                const down = event.key === Qt.Key_Down;
                const next = index < 0 ? (down ? 0 : rows.length - 1) : (index + (down ? 1 : -1) + rows.length) % rows.length;
                if (power)
                    selected = next;
                else
                    current = next;
            } else if (event.key === Qt.Key_Left || event.key === Qt.Key_Escape) {
                if (power)
                    power = false;
                else
                    Panels.close();
            } else if (event.key === Qt.Key_Right && !power && rows[index] && !rows[index][2]) {
                activate(rows[index]);
            } else if ((event.key === Qt.Key_Enter || event.key === Qt.Key_Return) && rows[index]) {
                activate(rows[index]);
            } else {
                const match = rows.find(item => item[1] === event.text.toLowerCase());
                if (!match)
                    return;
                activate(match);
            }
            event.accepted = true;
        }

        Panel {
            id: menu

            readonly property real position: Panels.at > 0 ? Panels.at - (scope.taskbar ? 100 : 24) : Settings.taskbarLeft ? 0 : parent.width / 2 - 260
            x: Math.max(0, Math.min(parent.width - width, position))
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            width: scope.taskbar ? 206 : 246
            height: column.implicitHeight + 12

            Column {
                id: column

                x: 4
                y: 6
                width: parent.width - 8

                Repeater {
                    model: scope.links
                    delegate: Column {
                        id: row

                        required property var modelData
                        required property int index
                        width: column.width

                        Rectangle {
                            visible: !scope.taskbar && (row.index === 6 || row.index === 11)
                            width: parent.width - 12
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 1
                            color: Theme.stroke
                        }

                        Entry {
                            width: parent.width
                            height: scope.line
                            title: row.modelData[0]
                            icon: row.modelData[3] ?? ""
                            highlight: scope.current === row.index
                            onClicked: scope.activate(row.modelData)

                            Icon {
                                visible: !row.modelData[2]
                                name: "chevron_right"
                                size: 14
                            }
                        }
                    }
                }
            }
        }

        Panel {
            visible: scope.power
            x: menu.x + menu.width + width < parent.width ? menu.x + menu.width : Math.max(0, menu.x - width)
            anchors.bottom: menu.bottom
            anchors.bottomMargin: scope.line
            width: 162
            height: options.implicitHeight + 12

            Column {
                id: options

                x: 4
                y: 6
                width: parent.width - 8
                Repeater {
                    model: scope.power ? scope.actions : []
                    delegate: Entry {
                        required property var modelData
                        required property int index
                        width: options.width
                        height: scope.line
                        title: modelData[0]
                        highlight: scope.selected === index
                        onClicked: scope.activate(modelData)
                    }
                }
            }
        }
    }
}
