import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components

Rectangle {
    id: root

    property var entry
    property bool selected: false

    signal hovered
    signal activated
    signal pinned

    height: 52
    radius: Theme.fluent ? Theme.size.control : Theme.size.radius
    color: selected ? (Theme.fluent ? Theme.alpha(Theme.c.onSurface, 0.08) : Theme.c.secondaryContainer) : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    IconImage {
        id: icon

        anchors.left: parent.left
        anchors.leftMargin: 12
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 32
        asynchronous: true
        visible: !root.entry?.glyph && !root.entry?.emoji
        source: root.entry?.glyph || root.entry?.emoji ? "" : Quickshell.iconPath(root.entry?.icon ?? "", "application-x-executable")
    }

    Rectangle {
        anchors.fill: icon
        visible: !!root.entry?.glyph || !!root.entry?.emoji
        radius: Theme.size.round
        color: root.selected ? Theme.c.secondary : Theme.c.surfaceContainerHighest

        Text {
            anchors.centerIn: parent
            visible: !!root.entry?.emoji
            text: root.entry?.emoji ?? ""
            font.family: "Noto Color Emoji"
            font.pixelSize: 20
        }

        Icon {
            anchors.centerIn: parent
            visible: !!root.entry?.glyph
            name: root.entry?.glyph ?? ""
            size: 18
            color: root.selected ? Theme.c.onSecondary : Theme.c.onSurfaceVariant
        }
    }

    Column {
        anchors.left: icon.right
        anchors.right: parent.right
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        anchors.verticalCenter: parent.verticalCenter

        Label {
            width: parent.width
            text: root.entry?.name ?? ""
            color: root.selected && !Theme.fluent ? Theme.c.onSecondaryContainer : Theme.c.onSurface
            font.weight: Font.Medium
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: root.entry?.comment || root.entry?.genericName || ""
            color: root.selected && !Theme.fluent ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
            font.pixelSize: Theme.font.small
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered()
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => mouse.button === Qt.RightButton ? root.pinned() : root.activated()
    }
}
