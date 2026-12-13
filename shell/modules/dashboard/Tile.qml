import QtQuick
import qs.theme
import qs.components
import qs.services

Rectangle {
    id: root

    property string icon
    property string title
    property string detail
    property bool active: false
    property string more: ""

    signal clicked

    width: 136
    height: 60
    radius: Theme.size.radius
    color: active ? Theme.c.primaryContainer : area.containsMouse ? Theme.c.surfaceContainerHighest : Theme.c.surfaceContainerHigh

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Icon {
        id: glyph

        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        size: 22
        fill: root.active ? 1 : 0
        color: root.active ? Theme.c.onPrimaryContainer : Theme.c.onSurfaceVariant
    }

    Column {
        anchors.left: glyph.right
        anchors.right: chevron.visible ? chevron.left : parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: chevron.visible ? 0 : 8
        anchors.verticalCenter: parent.verticalCenter

        Label {
            width: parent.width
            text: root.title
            font.weight: Font.Medium
            color: root.active ? Theme.c.onPrimaryContainer : Theme.c.onSurface
        }

        Label {
            width: parent.width
            text: root.detail
            font.pixelSize: Theme.font.small
            color: root.active ? Theme.c.onPrimaryContainer : Theme.c.onSurfaceVariant
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton && root.more ? Panels.toggle(root.more) : root.clicked()
    }

    Button {
        id: chevron

        visible: root.more !== ""
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        icon: "chevron_right"
        iconSize: 18
        implicitWidth: 24
        implicitHeight: 40
        onClicked: Panels.toggle(root.more)
    }
}
