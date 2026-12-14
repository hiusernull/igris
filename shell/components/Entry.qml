import QtQuick
import qs.theme
import qs.services

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string detail: ""
    property bool highlight: false
    property bool interactive: true
    property bool card: false
    default property alias trailing: tail.data

    signal clicked

    implicitHeight: Math.max(card ? (Theme.fluent ? 68 : 64) : 52, column.implicitHeight + 16)
    readonly property bool flat: Theme.fluent
    readonly property color ink: highlight && !flat ? Theme.c.onSecondaryContainer : Theme.c.onSurface

    radius: flat ? Theme.size.control : card ? 8 : Theme.size.radius
    color: flat ? (interactive && area.containsMouse ? Theme.alpha(Theme.c.onSurface, card ? 0.08 : 0.06) : highlight ? Theme.alpha(Theme.c.onSurface, 0.05) : card ? Theme.alpha("#ffffff", Theme.mode === "light" && !Settings.contrast ? 0.70 : 0.055) : "transparent") : highlight ? Theme.c.secondaryContainer : interactive && area.containsMouse ? Theme.c.surfaceContainerHigh : card ? Theme.c.surfaceContainer : "transparent"
    border.width: flat && card ? 1 : 0
    border.color: Theme.mode === "dark" ? Qt.rgba(0, 0, 0, 0.1) : Qt.rgba(0, 0, 0, 0.06)

    Rectangle {
        visible: root.flat && root.highlight
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: 3
        height: 16
        radius: 2
        color: Theme.c.primary
    }

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: root.interactive
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (root.interactive)
            root.clicked()
    }

    Icon {
        id: glyph

        visible: root.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: root.card ? 20 : 14
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: root.card ? 22 : 20
        fill: root.highlight ? 1 : 0
        color: root.flat ? Theme.c.onSurface : root.highlight ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
    }

    Column {
        id: column

        anchors.left: glyph.visible ? glyph.right : parent.left
        anchors.right: tail.left
        anchors.leftMargin: 14
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter

        Label {
            width: parent.width
            text: root.title
            color: root.ink
            font.weight: root.flat ? Font.Normal : Font.Medium
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: root.detail
            color: root.highlight && !root.flat ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
            font.pixelSize: Theme.font.small
        }
    }

    Row {
        id: tail

        anchors.right: parent.right
        anchors.rightMargin: root.card ? 18 : 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
    }
}
