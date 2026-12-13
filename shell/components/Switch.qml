import QtQuick
import qs.theme

Rectangle {
    id: root

    property bool checked: false

    signal toggled(bool value)

    implicitWidth: 44
    implicitHeight: 24
    radius: height / 2
    color: checked ? Theme.c.primary : Theme.c.surfaceContainerHighest
    border.width: checked ? 0 : 2
    border.color: Theme.c.outline

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Rectangle {
        width: root.checked ? 16 : 12
        height: width
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 4 : 6
        color: root.checked ? Theme.c.onPrimary : Theme.c.outline

        Behavior on x {
            NumberAnimation {
                duration: Theme.anim.fast
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
