import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services

Row {
    id: root

    property bool labels: false

    spacing: 2

    Repeater {
        model: ToplevelManager.toplevels

        Rectangle {
            id: task

            required property Toplevel modelData
            readonly property var entry: DesktopEntries.heuristicLookup(modelData.appId)

            implicitWidth: root.labels ? Math.min(200, title.implicitWidth + 46) : 36
            implicitHeight: 32
            radius: Theme.size.radius - 6
            color: modelData.activated ? Theme.alpha(Theme.c.onSurface, 0.1) : area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"
            anchors.verticalCenter: parent.verticalCenter

            IconImage {
                id: icon

                anchors.verticalCenter: parent.verticalCenter
                x: root.labels ? 8 : (parent.width - width) / 2
                implicitSize: 22
                asynchronous: true
                source: Quickshell.iconPath(task.entry?.icon ?? task.modelData.appId, "application-x-executable")
            }

            Text {
                id: title

                visible: root.labels
                anchors.left: icon.right
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, 146)
                text: task.modelData.title
                elide: Text.ElideRight
                color: Theme.c.onSurface
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 1
                width: task.modelData.activated ? 14 : 5
                height: 3
                radius: 2
                color: task.modelData.activated ? Theme.c.primary : Theme.c.onSurfaceVariant

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.anim.fast
                    }
                }
            }

            MouseArea {
                id: area

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                onClicked: mouse => mouse.button === Qt.MiddleButton ? task.modelData.close() : task.modelData.activated ? Windows.minimize() : Windows.raise(task.modelData)
            }
        }
    }
}
