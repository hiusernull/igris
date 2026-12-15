import QtQuick
import qs.theme
import qs.components
import qs.services

Repeater {
    model: ["hyprland", "terminal"]

    Preview {
        id: card

        required property string modelData
        readonly property bool plain: modelData === "terminal"
        title: plain ? "Terminal" : "Hyprland"
        detail: plain ? "Super+Shift+F12 to return" : "Floating bar, launcher and sidebar"
        chosen: Theme.style === modelData
        onPicked: Panels.selectProfile(modelData)

        Rectangle {
            visible: card.plain
            anchors.fill: parent
            color: "#101215"
            radius: 6

            Label {
                x: 8
                y: 6
                text: "~ $ ▏"
                color: "#dce1e7"
                font.family: "monospace"
            }
        }

        Item {
            anchors.fill: parent
            visible: !card.plain

            Repeater {
                model: [0, 1, 2]
                Rectangle {
                    required property int modelData
                    x: modelData === 0 ? 6 : modelData === 1 ? (parent.width - width) / 2 : parent.width - width - 6
                    y: 5
                    height: 11
                    radius: 6
                    width: modelData === 1 ? 45 : 58
                    color: Theme.c.surfaceContainerLowest

                    Row {
                        anchors.centerIn: parent
                        spacing: 4
                        Repeater {
                            model: modelData === 1 ? 1 : 5
                            Rectangle {
                                required property int index
                                width: parent.parent.modelData === 1 ? 25 : index ? 4 : 12
                                height: 4
                                radius: 2
                                color: index ? Theme.c.onSurfaceVariant : Theme.c.primary
                            }
                        }
                    }
                }
            }

            Rectangle {
                x: 6
                y: 22
                width: parent.width * 0.6
                height: parent.height - 28
                radius: 8
                color: Theme.c.surfaceContainer
                border.color: Theme.c.primary
                Column {
                    x: 9
                    y: 11
                    spacing: 6
                    Repeater {
                        model: [48, 78, 64, 54, 82]
                        Rectangle {
                            required property int modelData
                            width: modelData
                            height: 3
                            radius: 2
                            color: Theme.alpha(Theme.c.primary, 0.6)
                        }
                    }
                }
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 6
                y: 22
                width: parent.width * 0.32
                height: parent.height - 28
                radius: 8
                color: Theme.c.surfaceContainerLowest

                Grid {
                    anchors.centerIn: parent
                    columns: 2
                    spacing: 5
                    Repeater {
                        model: 6
                        Rectangle {
                            required property int index
                            width: 27
                            height: 23
                            radius: 7
                            color: index === 0 || index === 3 ? Theme.c.primary : Theme.c.surfaceContainerHigh
                        }
                    }
                }
            }
        }
    }
}
