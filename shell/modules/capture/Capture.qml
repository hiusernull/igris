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
        property bool video: false

        function go(kind) {
            if (video)
                Record.start(kind === "region" ? "region" : "screen");
            else
                Shot.take(kind);
        }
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
        Keys.onReturnPressed: go(modes[index].kind)

        Panel {
            visible: Theme.fluent
            anchors.horizontalCenter: parent.horizontalCenter
            y: Theme.bottom ? 8 : 0
            width: bar.implicitWidth + 16
            height: 48

            Row {
                id: bar

                anchors.centerIn: parent
                spacing: 4

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 76
                    height: 32
                    radius: Theme.size.control
                    color: Theme.alpha(Theme.c.onSurface, 0.06)

                    Rectangle {
                        x: root.video ? 38 : 2
                        y: 2
                        width: 36
                        height: 28
                        radius: Theme.size.control
                        color: Theme.c.primary

                        Behavior on x {
                            NumberAnimation {
                                duration: Theme.anim.fast
                                easing.type: Easing.OutCubic
                            }
                        }
                    }

                    Repeater {
                        model: [["photo_camera", false], ["videocam", true]]

                        Item {
                            required property var modelData
                            required property int index

                            x: 2 + index * 36
                            y: 2
                            width: 36
                            height: 28

                            Icon {
                                anchors.centerIn: parent
                                text: parent.modelData[0]
                                size: 18
                                color: root.video === parent.modelData[1] ? Theme.c.onPrimary : Theme.c.onSurface
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.video = parent.modelData[1]
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 24
                    color: Theme.stroke
                }

                Repeater {
                    model: root.modes

                    Button {
                        required property var modelData
                        required property int index

                        anchors.verticalCenter: parent.verticalCenter
                        visible: !root.video || modelData.kind !== "window"
                        icon: modelData.icon
                        active: root.index === index
                        onHoveredChanged: if (hovered)
                            root.index = index
                        onClicked: root.go(modelData.kind)
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 24
                    color: Theme.stroke
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !root.video
                    icon: "timer"
                    text: Shot.delay === 0 ? "No delay" : Shot.delay + "s"
                    onClicked: Shot.delay = Shot.delay === 0 ? 3 : Shot.delay === 3 ? 5 : Shot.delay === 5 ? 10 : 0
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "edit"
                    enabled: Shot.last !== ""
                    opacity: enabled ? 1 : 0.4
                    onClicked: {
                        Panels.close();
                        Shot.edit();
                    }
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "folder_open"
                    onClicked: {
                        Panels.close();
                        Quickshell.execDetached(["xdg-open", root.video ? Settings.videos : Settings.screenshots]);
                    }
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "close"
                    onClicked: Panels.close()
                }
            }
        }

        Panel {
            visible: !Theme.fluent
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
