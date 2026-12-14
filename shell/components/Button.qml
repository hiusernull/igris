import QtQuick
import qs.theme

Rectangle {
    id: root

    property string icon: ""
    property string text: ""
    property bool active: false
    property int iconSize: 18
    property bool trailing: false
    property bool outlined: false
    readonly property bool hovered: area.containsMouse

    signal clicked
    signal rightClicked
    signal scrolled(int delta)

    activeFocusOnTab: (Theme.mac || Theme.windowsFamily)
    Keys.onPressed: event => {
        if (activeFocusOnTab && [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter].includes(event.key)) {
            if (!event.isAutoRepeat)
                clicked();
            event.accepted = true;
        }
    }

    implicitHeight: Theme.legacy ? Math.max(23, Theme.font.body + 10) : Theme.mac && text ? Math.max(27, Theme.font.body + 10) : 32
    implicitWidth: Theme.legacy ? Math.max(text ? 72 : 24, row.implicitWidth + (text ? 20 : 8)) : row.implicitWidth + (text ? 24 : 0) + (text ? 0 : 32 - iconSize)
    radius: Theme.legacy ? Theme.size.control : Theme.mac && text && !Theme.glass ? 8 : Theme.fluent ? Theme.size.control : Theme.size.round
    border.width: Theme.legacy ? 0 : activeFocusOnTab && activeFocus ? 2 : outlined && !active ? 1 : 0
    border.color: Theme.windowsFamily && activeFocus ? Theme.c.onSurface : Theme.mac ? Theme.macAccent : Theme.stroke
    color: Theme.legacy ? "transparent" : Theme.mac ? (active ? Theme.macAccent : Theme.alpha(Theme.c.onSurface, area.pressed ? 0.19 : hovered ? 0.13 : text ? 0.07 : 0)) : active ? Theme.c.primary : hovered ? Theme.alpha(Theme.c.onSurface, 0.08) : outlined ? Theme.alpha(Theme.c.onSurface, 0.04) : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Loader {
        anchors.fill: parent
        active: Theme.legacy
        sourceComponent: LegacyFace {
            down: area.pressed
            hot: area.containsMouse
            marked: root.activeFocus || root.active
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        anchors.verticalCenterOffset: Theme.legacy && area.pressed ? 1 : 0
        spacing: 6
        layoutDirection: root.trailing ? Qt.RightToLeft : Qt.LeftToRight

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: root.iconSize
            fill: root.active ? 1 : 0
            color: Theme.legacy ? (root.enabled ? "#000000" : "#808080") : root.active ? (Theme.mac ? Theme.macInk : Theme.c.onPrimary) : Theme.c.onSurface
            anchors.verticalCenter: parent.verticalCenter
        }

        Label {
            visible: root.text !== ""
            text: root.text
            color: Theme.legacy ? (root.enabled ? "#000000" : "#808080") : root.active ? (Theme.mac ? Theme.macInk : Theme.c.onPrimary) : Theme.c.onSurface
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
