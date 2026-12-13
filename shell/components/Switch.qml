import QtQuick
import qs.theme

Rectangle {
    id: root

    property bool checked: false

    signal toggled(bool value)

    implicitWidth: Theme.fluent ? 40 : 44
    implicitHeight: Theme.fluent ? 20 : 24
    radius: height / 2
    color: checked ? Theme.c.primary : Theme.fluent ? "transparent" : Theme.c.surfaceContainerHighest
    border.width: checked ? 0 : Theme.fluent ? 1 : 2
    border.color: Theme.c.outline

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Rectangle {
        width: Theme.fluent ? (hover.containsMouse ? 14 : 12) : root.checked ? 16 : 12
        height: width
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 4 : Theme.fluent ? 4 : 6
        color: root.checked ? Theme.c.onPrimary : Theme.c.outline

        Behavior on x {
            NumberAnimation {
                duration: Theme.anim.fast
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        id: hover

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
