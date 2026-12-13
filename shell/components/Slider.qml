import QtQuick
import qs.theme

Item {
    id: root

    property real value: 0
    property string icon: ""

    signal moved(real value)

    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        radius: Theme.size.round
        color: Theme.c.surfaceContainerHighest

        Rectangle {
            width: Math.max(height, parent.width * Math.min(1, root.value))
            height: parent.height
            radius: Theme.size.round
            color: Theme.c.primary

            Behavior on width {
                enabled: !area.pressed
                NumberAnimation {
                    duration: Theme.anim.fast
                }
            }
        }

        Icon {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            fill: 1
            color: Theme.c.onPrimary
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.moved(Math.max(0, Math.min(1, mouse.x / width)))
        onPositionChanged: mouse => pressed && root.moved(Math.max(0, Math.min(1, mouse.x / width)))
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
