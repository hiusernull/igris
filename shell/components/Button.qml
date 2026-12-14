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

    implicitHeight: Theme.mac && text ? Math.max(27, Theme.font.body + 10) : 32
    implicitWidth: row.implicitWidth + (text ? 24 : 0) + (text ? 0 : 32 - iconSize)
    radius: Theme.mac && text && !Theme.glass ? 8 : Theme.fluent ? Theme.size.control : Theme.size.round
    border.width: activeFocusOnTab && activeFocus ? 2 : outlined && !active ? 1 : 0
    border.color: Theme.windowsFamily && activeFocus ? Theme.c.onSurface : Theme.mac ? Theme.macAccent : Theme.stroke
    color: Theme.mac ? (active ? Theme.macAccent : Theme.alpha(Theme.c.onSurface, area.pressed ? 0.19 : hovered ? 0.13 : text ? 0.07 : 0)) : active ? Theme.c.primary : hovered ? Theme.alpha(Theme.c.onSurface, 0.08) : outlined ? Theme.alpha(Theme.c.onSurface, 0.04) : "transparent"

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 6
        layoutDirection: root.trailing ? Qt.RightToLeft : Qt.LeftToRight

        Icon {
            visible: root.icon !== ""
            name: root.icon
            size: root.iconSize
            fill: root.active ? 1 : 0
            color: root.active ? (Theme.mac ? Theme.macInk : Theme.c.onPrimary) : Theme.c.onSurface
            anchors.verticalCenter: parent.verticalCenter
        }

        Label {
            visible: root.text !== ""
            text: root.text
            color: root.active ? (Theme.mac ? Theme.macInk : Theme.c.onPrimary) : Theme.c.onSurface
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
