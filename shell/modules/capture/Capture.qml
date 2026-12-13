import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "capture"
    dim: true

    content: FocusScope {
        id: root

        property int index: 0
        readonly property var modes: [
            {
                icon: "crop",
                name: "Region",
                kind: "region"
            },
            {
                icon: "select_window",
                name: "Window",
                kind: "window"
            },
            {
                icon: "fullscreen",
                name: "Screen",
                kind: "screen"
            }
        ]

        focus: true
        Keys.onLeftPressed: index = (index + 2) % 3
        Keys.onRightPressed: index = (index + 1) % 3
        Keys.onReturnPressed: Shot.take(modes[index].kind)

        Panel {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            width: column.implicitWidth + Theme.size.pad * 2
            height: column.implicitHeight + Theme.size.pad * 2

            Column {
                id: column

                anchors.centerIn: parent
                spacing: Theme.size.gap

                Row {
                    spacing: Theme.size.gap

                    Repeater {
                        model: root.modes

                        Rectangle {
                            id: card

                            required property var modelData
                            required property int index
                            readonly property bool selected: root.index === index

                            width: 112
                            height: 96
                            radius: Theme.size.radius
                            color: selected ? Theme.c.primaryContainer : Theme.c.surfaceContainerHigh

                            Column {
                                anchors.centerIn: parent
                                spacing: 8

                                Icon {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: card.modelData.icon
                                    size: 28
                                    fill: card.selected ? 1 : 0
                                    color: card.selected ? Theme.c.onPrimaryContainer : Theme.c.onSurface
                                }

                                Label {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: card.modelData.name
                                    color: card.selected ? Theme.c.onPrimaryContainer : Theme.c.onSurfaceVariant
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.index = card.index
                                onClicked: Shot.take(card.modelData.kind)
                            }
                        }
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 4

                    Repeater {
                        model: [0, 3, 5, 10]

                        Button {
                            required property int modelData

                            text: modelData === 0 ? "Now" : modelData + "s"
                            active: Shot.delay === modelData
                            onClicked: Shot.delay = modelData
                        }
                    }

                    Item {
                        width: 12
                        height: 1
                    }

                    Button {
                        icon: "edit"
                        text: "Edit last"
                        enabled: Shot.last !== ""
                        opacity: enabled ? 1 : 0.4
                        onClicked: {
                            Panels.close();
                            Shot.edit();
                        }
                    }

                    Button {
                        icon: "folder_open"
                        onClicked: {
                            Panels.close();
                            Quickshell.execDetached(["xdg-open", Settings.screenshots]);
                        }
                    }

                    Item {
                        width: 12
                        height: 1
                    }

                    Button {
                        icon: "videocam"
                        text: root.modes[root.index].kind === "window" ? "Record screen" : "Record " + root.modes[root.index].name.toLowerCase()
                        onClicked: Record.start(root.modes[root.index].kind === "region" ? "region" : "screen")
                    }
                }
            }
        }
    }
}
