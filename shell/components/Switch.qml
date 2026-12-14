import QtQuick
import qs.theme

Rectangle {
    id: root

    property bool checked: false

    signal toggled(bool value)

    activeFocusOnTab: (Theme.mac || Theme.windowsFamily)
    Keys.onSpacePressed: event => {
        event.accepted = activeFocusOnTab;
        if (event.accepted && !event.isAutoRepeat)
            toggled(!checked);
    }
    implicitWidth: Theme.legacy ? 17 : Theme.mac ? 35 : Theme.fluent ? 40 : 44
    implicitHeight: Theme.legacy ? 17 : Theme.mac ? 21 : Theme.fluent ? 20 : 24
    radius: height / 2
    color: Theme.legacy ? "transparent" : Theme.mac ? (checked ? Theme.macAccent : Theme.alpha(Theme.c.onSurface, 0.22)) : checked ? Theme.c.primary : Theme.fluent ? "transparent" : Theme.c.surfaceContainerHighest
    border.width: Theme.legacy ? 0 : activeFocus && activeFocusOnTab ? 2 : Theme.mac ? 0 : checked ? 0 : Theme.fluent ? 1 : 2
    border.color: activeFocus && Theme.windowsFamily ? Theme.c.onSurface : Theme.c.outline

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Loader {
        anchors.centerIn: parent
        width: 14
        height: 14
        active: Theme.legacy
        sourceComponent: LegacyFace {
            field: true
            marked: root.activeFocus

            Text {
                anchors.centerIn: parent
                visible: root.checked
                text: "✓"
                font.pixelSize: 13
                font.bold: true
                color: Theme.classic ? "#000000" : "#21a121"
            }
        }
    }

    Rectangle {
        visible: !Theme.legacy
        width: Theme.mac ? parent.height - 4 : Theme.fluent ? (hover.containsMouse ? 14 : 12) : root.checked ? 16 : 12
        height: width
        radius: width / 2
        anchors.verticalCenter: parent.verticalCenter
        x: Theme.mac ? (root.checked ? parent.width - width - 2 : 2) : root.checked ? parent.width - width - 4 : Theme.fluent ? 4 : 6
        color: Theme.mac ? "#ffffff" : root.checked ? Theme.c.onPrimary : Theme.c.outline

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
