import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Item {
    id: root

    required property var apps
    readonly property var kinds: [
        {
            name: "Productivity",
            keys: ["Office", "TextEditor", "WordProcessor", "Spreadsheet", "Presentation", "Calendar", "ContactManagement"]
        },
        {
            name: "Internet",
            keys: ["Network", "WebBrowser", "Email", "Chat", "InstantMessaging"]
        },
        {
            name: "Development",
            keys: ["Development", "IDE", "Debugger"]
        },
        {
            name: "Creativity",
            keys: ["Graphics", "AudioVideo", "Audio", "Video", "Photography"]
        },
        {
            name: "Games",
            keys: ["Game"]
        },
        {
            name: "Utilities & Tools",
            keys: ["Utility", "System", "Settings", "FileManager", "TerminalEmulator", "Security"]
        }
    ]
    readonly property var groups: {
        const out = kinds.map(k => ({
                    name: k.name,
                    apps: []
                }));
        const other = {
            name: "Other",
            apps: []
        };
        for (const app of apps) {
            const cats = app.categories ?? [];
            const at = kinds.findIndex(k => k.keys.some(key => cats.includes(key)));
            (at >= 0 ? out[at] : other).apps.push(app);
        }
        return out.concat([other]).filter(g => g.apps.length > 0);
    }
    signal launched(var entry)
    signal requested(var entry, var item, real x, real y)
    signal selected(var group)

    implicitHeight: Math.ceil(groups.length / grid.columns) * 154

    Grid {
        id: grid

        width: parent.width
        columns: width >= 530 ? 3 : 2

        Repeater {
            model: root.groups
            delegate: Item {
                id: cell

                required property var modelData

                width: grid.width / grid.columns
                height: 154

                Rectangle {
                    id: box

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 6
                    width: parent.width - 14
                    height: 112
                    radius: Theme.size.overlay
                    color: area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : Theme.alpha("#ffffff", Theme.mode === "light" ? 0.52 : 0.05)
                    border.width: 1
                    border.color: Theme.stroke

                    Grid {
                        anchors.centerIn: parent
                        columns: 2
                        spacing: 12

                        Repeater {
                            model: cell.modelData.apps.slice(0, cell.modelData.apps.length > 4 ? 3 : 4)

                            IconImage {
                                required property var modelData

                                implicitSize: 34
                                asynchronous: true
                                source: Quickshell.iconPath(modelData.icon ?? "", "application-x-executable")

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: mouse => mouse.button === Qt.RightButton ? root.requested(parent.modelData, parent, mouse.x, mouse.y) : root.launched(parent.modelData)
                                }
                            }
                        }

                        Rectangle {
                            visible: cell.modelData.apps.length > 4
                            width: 34
                            height: 34
                            radius: Theme.size.control
                            color: Theme.alpha(Theme.c.onSurface, 0.06)

                            Grid {
                                anchors.centerIn: parent
                                columns: 2
                                spacing: 2

                                Repeater {
                                    model: cell.modelData.apps.slice(3, 7)

                                    IconImage {
                                        required property var modelData

                                        implicitSize: 14
                                        asynchronous: true
                                        source: Quickshell.iconPath(modelData.icon ?? "", "application-x-executable")
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: area

                        anchors.fill: parent
                        z: -1
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selected(cell.modelData)
                    }
                }

                Label {
                    anchors.top: box.bottom
                    anchors.topMargin: 8
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.modelData.name
                    font.pixelSize: Theme.font.small + 1
                }
            }
        }
    }
}
