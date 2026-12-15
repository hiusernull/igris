import QtQuick
import qs.theme

Item {
    id: root

    property real value: 0
    property string icon: ""
    readonly property real level: Math.max(0, Math.min(1, value))

    signal moved(real value)

    readonly property bool thin: Theme.windowsFamily || Theme.mac || Theme.gnome || Theme.plasma
    activeFocusOnTab: enabled
    Keys.onPressed: event => {
        if (activeFocusOnTab && [Qt.Key_Left, Qt.Key_Right].includes(event.key)) {
            moved(Math.max(0, Math.min(1, value + (event.key === Qt.Key_Left ? -0.05 : 0.05))));
            event.accepted = true;
        }
    }
    implicitHeight: Theme.legacy ? 26 : 36

    function pick(x) {
        root.moved(Math.max(0, Math.min(1, (x - rail.x) / rail.width)));
    }

    Rectangle {
        visible: !root.thin
        anchors.fill: parent
        radius: Theme.size.round
        color: Theme.c.surfaceContainerHighest
        border.width: root.activeFocus && Theme.windowsFamily ? 2 : 0
        border.color: Theme.c.onSurface

        Rectangle {
            width: Math.max(height, parent.width * root.level)
            height: parent.height
            radius: Theme.size.round
            color: Theme.mac ? Theme.macAccent : Theme.c.primary

            Behavior on width {
                enabled: !area.pressed
                NumberAnimation {
                    duration: Theme.anim.fast
                }
            }
        }

        Icon {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            name: root.icon
            fill: 1
            color: Theme.c.onPrimary
        }
    }

    Icon {
        id: glyph

        visible: root.thin && root.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: 18
        color: Theme.c.onSurface
    }

    Item {
        id: rail

        visible: root.thin
        x: glyph.visible ? glyph.width + 14 : 10
        width: parent.width - x - 10
        height: parent.height

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 4
            radius: 2
            color: Theme.alpha(Theme.c.onSurface, Theme.mac ? 0.18 : 0.45)
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width * root.level
            visible: !Theme.legacy
            height: 4
            radius: 2
            color: Theme.mac ? Theme.macAccent : Theme.c.primary
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width * root.level - width / 2
            width: Theme.legacy ? 12 : 20
            height: 20
            radius: Theme.legacy ? 0 : 10
            color: Theme.mac || Theme.gnome ? "white" : Theme.c.surfaceContainerHigh
            border.width: root.activeFocusOnTab && root.activeFocus ? 2 : 1
            border.color: root.activeFocus ? Theme.mac ? Theme.macAccent : Theme.c.onSurface : Theme.stroke

            Loader {
                active: Theme.legacy
                anchors.fill: parent
                sourceComponent: LegacyFace {
                    hot: area.containsMouse
                    marked: root.activeFocus
                }
            }

            Rectangle {
                visible: Theme.fluent
                anchors.centerIn: parent
                width: area.pressed ? 10 : area.containsMouse ? 14 : 12
                height: width
                radius: width / 2
                color: Theme.mac ? Theme.macAccent : Theme.c.primary

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.anim.fast
                    }
                }
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.thin ? root.pick(mouse.x) : root.moved(Math.max(0, Math.min(1, mouse.x / width)))
        onPositionChanged: mouse => pressed && (root.thin ? root.pick(mouse.x) : root.moved(Math.max(0, Math.min(1, mouse.x / width))))
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
