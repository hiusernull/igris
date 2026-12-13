import QtQuick
import qs.theme
import qs.components
import qs.services

Item {
    id: root

    property string icon
    property string title
    property bool active: false
    property string more: ""
    property string key: ""
    property bool editing: false
    property bool chosen: true

    signal clicked
    signal flip

    width: 96
    height: 76
    opacity: editing && !chosen ? 0.55 : 1

    Rectangle {
        id: face

        width: parent.width
        height: 48
        radius: Theme.size.control
        color: root.active ? (main.containsMouse ? Qt.lighter(Theme.c.primary, 1.08) : Theme.c.primary) : main.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.09) : Theme.alpha(Theme.c.onSurface, 0.05)
        border.width: root.active ? 0 : 1
        border.color: Theme.stroke

        Behavior on color {
            ColorAnimation {
                duration: Theme.anim.fast
            }
        }

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            x: (root.more ? split.x : parent.width) / 2 - width / 2
            name: root.icon
            size: 18
            fill: root.active ? 1 : 0
            color: root.active ? Theme.c.onPrimary : Theme.c.onSurface
        }

        MouseArea {
            id: main

            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => root.editing ? root.flip() : mouse.button === Qt.RightButton && root.more ? Panels.toggle(root.more) : root.clicked()
        }

        Rectangle {
            id: split

            visible: root.more !== "" && !root.editing
            x: parent.width - 32
            width: 1
            height: parent.height
            color: root.active ? Theme.alpha(Theme.c.onPrimary, 0.2) : Theme.stroke
        }

        Rectangle {
            visible: root.more !== "" && !root.editing
            x: split.x + 1
            width: parent.width - x
            height: parent.height
            radius: Theme.size.control
            color: side.containsMouse ? Theme.alpha(root.active ? Theme.c.onPrimary : Theme.c.onSurface, 0.1) : "transparent"

            Icon {
                anchors.centerIn: parent
                name: "chevron_right"
                size: 16
                color: root.active ? Theme.c.onPrimary : Theme.c.onSurface
            }

            MouseArea {
                id: side

                anchors.fill: parent
                hoverEnabled: true
                onClicked: Panels.toggle(root.more)
            }
        }
    }

    Label {
        anchors.top: face.bottom
        anchors.topMargin: 6
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        text: root.title
        elide: Text.ElideRight
        font.pixelSize: Theme.font.small + 1
    }

    Rectangle {
        visible: root.editing
        x: face.width - width / 2 - 2
        y: -width / 2 + 2
        width: 20
        height: 20
        radius: 10
        color: root.chosen ? Theme.c.surfaceContainerHighest : Theme.c.primary
        border.width: 1
        border.color: Theme.stroke

        Icon {
            anchors.centerIn: parent
            name: root.chosen ? "remove" : "add"
            size: 12
            color: root.chosen ? Theme.c.onSurface : Theme.c.onPrimary
        }
    }
}
