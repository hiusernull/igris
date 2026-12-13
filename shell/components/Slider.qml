import QtQuick
import qs.theme

Item {
    id: root

    property real value: 0
    property string icon: ""
    readonly property real level: Math.max(0, Math.min(1, value))

    signal moved(real value)

    implicitHeight: 36

    function pick(x) {
        root.moved(Math.max(0, Math.min(1, (x - rail.x) / rail.width)));
    }

    Rectangle {
        visible: !Theme.fluent
        anchors.fill: parent
        radius: Theme.size.round
        color: Theme.c.surfaceContainerHighest

        Rectangle {
            width: Math.max(height, parent.width * root.level)
            height: parent.height
            radius: Theme.size.round
            color: Theme.c.primary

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

        visible: Theme.fluent && root.icon !== ""
        anchors.verticalCenter: parent.verticalCenter
        name: root.icon
        size: 18
        color: Theme.c.onSurface
    }

    Item {
        id: rail

        visible: Theme.fluent
        x: glyph.visible ? glyph.width + 14 : 10
        width: parent.width - x - 10
        height: parent.height

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 4
            radius: 2
            color: Theme.alpha(Theme.c.onSurface, 0.45)
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width * root.level
            height: 4
            radius: 2
            color: Theme.c.primary
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            x: parent.width * root.level - width / 2
            width: 20
            height: 20
            radius: 10
            color: Theme.c.surfaceContainerHigh
            border.width: 1
            border.color: Theme.stroke

            Rectangle {
                anchors.centerIn: parent
                width: area.pressed ? 10 : area.containsMouse ? 14 : 12
                height: width
                radius: width / 2
                color: Theme.c.primary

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
        onPressed: mouse => Theme.fluent ? root.pick(mouse.x) : root.moved(Math.max(0, Math.min(1, mouse.x / width)))
        onPositionChanged: mouse => pressed && (Theme.fluent ? root.pick(mouse.x) : root.moved(Math.max(0, Math.min(1, mouse.x / width))))
        onWheel: wheel => root.moved(Math.max(0, Math.min(1, root.value + (wheel.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
