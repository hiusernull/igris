import QtQuick
import qs.theme
import qs.components

Column {
    id: root

    property string icon
    property string name
    property real value
    property string reading

    anchors.verticalCenter: parent.verticalCenter
    spacing: 3

    Row {
        spacing: 4

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            size: 14
            color: root.value > 0.85 ? Theme.c.error : Theme.c.primary
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.reading
            width: 30
            font.pixelSize: Theme.font.small
            font.family: Theme.font.mono
        }
    }

    Rectangle {
        width: 48
        height: 3
        radius: 2
        color: Theme.c.surfaceContainerHighest

        Rectangle {
            width: parent.width * Math.max(0, Math.min(1, root.value))
            height: parent.height
            radius: 2
            color: root.value > 0.85 ? Theme.c.error : Theme.c.primary

            Behavior on width {
                NumberAnimation {
                    duration: Theme.anim.slow
                }
            }
        }
    }
}
