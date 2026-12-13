import QtQuick
import qs.theme

Rectangle {
    id: root

    property string icon: ""
    property string title: ""
    property string detail: ""
    property bool highlight: false
    property bool interactive: true
    default property alias trailing: tail.data

    signal clicked

    implicitHeight: Math.max(52, column.implicitHeight + 16)
    radius: Theme.size.radius
    color: highlight ? Theme.c.secondaryContainer : interactive && area.containsMouse ? Theme.c.surfaceContainerHigh : "transparent"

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
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        size: 20
        fill: root.highlight ? 1 : 0
        color: root.highlight ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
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
            color: root.highlight ? Theme.c.onSecondaryContainer : Theme.c.onSurface
            font.weight: Font.Medium
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: root.detail
            color: root.highlight ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
            font.pixelSize: Theme.font.small
        }
    }

    Row {
        id: tail

        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
    }
}
