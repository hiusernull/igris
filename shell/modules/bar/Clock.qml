import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Rectangle {
    id: root

    implicitWidth: row.implicitWidth + 20
    implicitHeight: Theme.size.bar - 8
    radius: Theme.fluent ? Theme.size.control : 6
    color: Panels.open === "center" ? Theme.alpha(Theme.c.onSurface, 0.12) : area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 10

        Row {
            visible: Focus.running && Theme.fluent
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "timer"
                size: 16
                color: Theme.c.primary
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Focus.shown
                font.pixelSize: Theme.font.small
            }
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter

            Label {
                anchors.right: parent.right
                text: Qt.formatDateTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                font.pixelSize: Theme.fluent ? 12 : Settings.showDate ? Theme.font.small : Theme.font.body
                font.weight: Theme.fluent ? Font.Normal : Font.Medium
            }

            Label {
                visible: Settings.showDate
                anchors.right: parent.right
                text: Qt.formatDateTime(clock.date, Settings.dateFormat)
                font.pixelSize: Theme.fluent ? 12 : Theme.font.small - 1
                color: Theme.fluent ? Theme.c.onSurface : Theme.c.onSurfaceVariant
            }
        }

        Item {
            width: 20
            height: 20
            anchors.verticalCenter: parent.verticalCenter

            Icon {
                anchors.centerIn: parent
                name: Settings.dnd ? "notifications_off" : Notifs.unread > 0 ? "notifications_unread" : "notifications"
                size: Theme.fluent ? 16 : 18
                fill: Notifs.unread > 0 ? 1 : 0
                color: Settings.dnd ? Theme.c.tertiary : Notifs.unread > 0 ? Theme.c.primary : Theme.c.onSurface
            }

            Rectangle {
                visible: Notifs.unread > 0 && !Settings.dnd
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: -5
                anchors.topMargin: -4
                width: 14
                height: 14
                radius: 7
                color: Theme.c.error

                Text {
                    anchors.centerIn: parent
                    text: Math.min(Notifs.unread, 9)
                    color: Theme.c.onError
                    font.family: Theme.font.mono
                    font.pixelSize: 9
                    font.bold: true
                }
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton && Theme.fluent)
                Panels.settings("time");
            else if (mouse.button === Qt.MiddleButton)
                Settings.dnd = !Settings.dnd;
            else if (mouse.button === Qt.LeftButton)
                Panels.toggle("center");
        }
    }
}
