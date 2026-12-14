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

    property bool lifted: false
    property point origin

    signal clicked
    signal flip
    signal dragged(real x, real y)
    signal dropped

    Behavior on x {
        enabled: !root.lifted
        NumberAnimation {
            duration: Theme.anim.fast
        }
    }

    Behavior on y {
        enabled: !root.lifted
        NumberAnimation {
            duration: Theme.anim.fast
        }
    }

    width: 96
    height: 76
    opacity: lifted ? 0.6 : editing && !chosen ? 0.55 : 1

    Rectangle {
        id: face

        width: parent.width
        height: 48
        radius: Theme.size.control
        color: root.active ? (main.containsMouse ? Qt.lighter(Theme.c.primary, 1.08) : Theme.c.primary) : main.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.09) : Theme.alpha("#ffffff", Theme.mode === "light" ? 0.64 : 0.06)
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
            preventStealing: root.lifted
            onPressed: mouse => root.origin = Qt.point(mouse.x, mouse.y)
            onPositionChanged: mouse => {
                if (!root.editing || !root.chosen || !pressed)
                    return;
                if (!root.lifted && Math.abs(mouse.x - root.origin.x) + Math.abs(mouse.y - root.origin.y) > 10)
                    root.lifted = true;
                if (root.lifted) {
                    const at = mapToItem(root.parent, mouse.x, mouse.y);
                    root.dragged(at.x, at.y);
                }
            }
            onReleased: if (root.lifted) {
                root.dropped();
                Qt.callLater(() => root.lifted = false);
            }
            onCanceled: if (root.lifted) {
                root.lifted = false;
                root.dropped();
            }
            onClicked: mouse => root.lifted ? undefined : root.editing ? root.flip() : mouse.button === Qt.RightButton && root.more ? Panels.toggle(root.more) : root.clicked()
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

        MouseArea {
            anchors.fill: parent
            onClicked: root.flip()
        }
    }
}
