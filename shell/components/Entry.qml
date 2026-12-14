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

    readonly property bool stacked: (Theme.mac || Theme.legacy) && card && tail.implicitWidth > 0 && width - tail.implicitWidth < 60 + 10 * Theme.font.body
    implicitHeight: stacked ? column.implicitHeight + tail.implicitHeight + 28 : Theme.legacy ? Math.max(32, column.implicitHeight + 12, tail.implicitHeight + 8) : Theme.mac ? Math.max(card ? 43 : 38, tail.implicitHeight + 10, column.implicitHeight + 17) : Math.max(card ? (Theme.fluent ? 68 : 64) : 52, column.implicitHeight + 16)
    readonly property bool flat: Theme.fluent
    readonly property color ink: highlight && !flat ? Theme.c.onSecondaryContainer : Theme.c.onSurface

    readonly property color macFill: highlight ? Theme.alpha(Theme.macAccent, 0.22) : card ? Theme.macCard : "transparent"
    activeFocusOnTab: (Theme.mac || Theme.windowsFamily) && interactive
    Keys.onPressed: event => {
        if (activeFocusOnTab && [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
            if (!event.isAutoRepeat)
                clicked();
            event.accepted = true;
        }
    }

    radius: Theme.legacy ? 0 : Theme.mac ? (Theme.glass ? 16 : 12) : flat ? Theme.size.control : card ? 8 : Theme.size.radius
    color: Theme.legacy ? (highlight ? Theme.c.primaryContainer : interactive && area.containsMouse ? Theme.c.surfaceContainerHigh : "transparent") : Theme.mac ? (interactive && area.containsMouse ? Qt.tint(macFill, Theme.alpha(Theme.c.onSurface, 0.06)) : macFill) : flat ? (interactive && area.containsMouse ? Theme.alpha(Theme.c.onSurface, card ? 0.08 : 0.06) : highlight ? Theme.alpha(Theme.c.onSurface, 0.05) : card ? Theme.alpha("#ffffff", Theme.mode === "light" && !Settings.contrast ? 0.70 : 0.055) : "transparent") : highlight ? Theme.c.secondaryContainer : interactive && area.containsMouse ? Theme.c.surfaceContainerHigh : card ? Theme.c.surfaceContainer : "transparent"
    border.width: activeFocusOnTab && activeFocus ? 2 : (flat || Theme.mac) && card ? 1 : 0
    border.color: Theme.windowsFamily && activeFocus ? Theme.c.onSurface : Theme.mac && activeFocus ? Theme.macAccent : Theme.fluent ? Theme.alpha("#000000", Theme.mode === "dark" ? 0.1 : 0.06) : Theme.stroke

    Rectangle {
        visible: root.flat && root.highlight
        anchors.verticalCenter: parent.verticalCenter
        x: 0
        width: 3
        height: 16
        radius: 2
        color: Theme.c.primary
    }

    Rectangle {
        visible: Theme.legacy && root.card
        width: parent.width
        anchors.bottom: parent.bottom
        height: 1
        color: Theme.luna ? "#dae4f3" : "#b5b2ac"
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

        visible: !Theme.legacy && root.icon !== ""
        anchors.left: parent.left
        anchors.leftMargin: Theme.mac ? 13 : root.card ? 20 : 14
        anchors.verticalCenter: root.stacked ? column.verticalCenter : parent.verticalCenter
        name: root.icon
        size: Theme.mac ? 18 : root.card ? 22 : 20
        fill: root.highlight ? 1 : 0
        color: root.flat ? Theme.c.onSurface : root.highlight ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
    }

    Column {
        id: column

        anchors.left: glyph.visible ? glyph.right : parent.left
        anchors.right: root.stacked ? parent.right : tail.left
        anchors.leftMargin: Theme.legacy ? 7 : Theme.mac && glyph.visible ? 10 : 14
        anchors.rightMargin: 8
        anchors.verticalCenter: root.stacked ? undefined : parent.verticalCenter
        anchors.top: root.stacked ? parent.top : undefined
        anchors.topMargin: 9

        Label {
            width: parent.width
            text: root.title
            wrapMode: Theme.mac || Theme.legacy ? Text.Wrap : Text.NoWrap
            maximumLineCount: Theme.mac || Theme.legacy ? 3 : 1
            color: root.ink
            font.weight: Theme.luna ? Font.DemiBold : root.flat || Theme.classic ? Font.Normal : Font.Medium
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: root.detail
            wrapMode: Theme.mac || Theme.legacy ? Text.Wrap : Text.NoWrap
            maximumLineCount: Theme.mac || Theme.legacy ? 4 : 1
            color: root.highlight && !root.flat ? Theme.c.onSecondaryContainer : Theme.c.onSurfaceVariant
            font.pixelSize: Theme.font.small
        }
    }

    Row {
        id: tail

        anchors.right: parent.right
        anchors.rightMargin: Theme.legacy ? 7 : Theme.mac ? 13 : root.card ? 18 : 10
        anchors.verticalCenter: root.stacked ? undefined : parent.verticalCenter
        anchors.bottom: root.stacked ? parent.bottom : undefined
        anchors.bottomMargin: 9
        spacing: 4
    }
}
