import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "layouts"

    content: FocusScope {
        focus: true

        Panel {
            anchors.right: parent.right
            anchors.rightMargin: 260
            anchors.bottom: Settings.barBottom ? parent.bottom : undefined
            width: 280
            height: column.implicitHeight + Theme.size.pad * 2
            Component.onCompleted: Keyboard.refresh()

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: 4

                Label {
                    text: "Keyboard layout"
                    font.weight: Font.DemiBold
                    bottomPadding: 6
                }

                Repeater {
                    model: Keyboard.names

                    Rectangle {
                        id: row

                        required property string modelData
                        required property int index
                        readonly property bool chosen: modelData === Keyboard.layout

                        width: column.width
                        height: 44
                        radius: Theme.size.radius - 6
                        color: chosen ? Theme.c.secondaryContainer : rowArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                        Rectangle {
                            visible: row.chosen
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            width: 3
                            height: 18
                            radius: 2
                            color: Theme.c.primary
                        }

                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData
                            color: row.chosen ? Theme.c.onSecondaryContainer : Theme.c.onSurface
                        }

                        MouseArea {
                            id: rowArea

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Keyboard.use(row.index)
                        }
                    }
                }

                Label {
                    width: column.width
                    topPadding: 6
                    text: "Add more with xkb_layout, comma separated, in ~/.config/sway/config."
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.font.small
                    color: Theme.c.onSurfaceVariant
                }
            }
        }
    }
}
