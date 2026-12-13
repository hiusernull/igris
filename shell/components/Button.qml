import QtQuick
import qs.theme

Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property bool active: false
    property int iconSize: 18
    readonly property bool hovered: area.containsMouse

    signal clicked
    signal rightClicked
    signal scrolled(int delta)

    implicitHeight: 32
    implicitWidth: row.implicitWidth + (text ? 24 : 0) + (text ? 0 : 32 - iconSize)
    radius: Theme.fluent ? Theme.size.control : Theme.size.round
    color: active ? Theme.c.primary : hovered ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 6

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: root.iconSize
            fill: root.active ? 1 : 0
            color: root.active ? Theme.c.onPrimary : Theme.c.onSurface
            anchors.verticalCenter: parent.verticalCenter
        }

        Label {
            visible: root.text !== ""
            text: root.text
            color: root.active ? Theme.c.onPrimary : Theme.c.onSurface
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? root.rightClicked() : root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }
}
