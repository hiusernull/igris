import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Row {
    id: root

    spacing: 4

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Button {
        text: Qt.formatDateTime(clock.date, (Settings.showDate ? "ddd d MMM  " : "") + (Settings.clock24 ? "HH:mm" : "h:mm AP"))
        active: Panels.open === "dashboard"
        onClicked: Panels.toggle("dashboard")
        anchors.verticalCenter: parent.verticalCenter
    }

    Button {
        visible: Media.player !== null && Media.playing
        icon: "graphic_eq"
        onClicked: Media.player.togglePlaying()
        onScrolled: delta => delta > 0 ? Media.player.previous() : Media.player.next()
        anchors.verticalCenter: parent.verticalCenter
    }

    Rectangle {
        visible: Notifs.unread > 0 && !Settings.dnd
        width: 18
        height: 18
        radius: 9
        color: Theme.c.primary
        anchors.verticalCenter: parent.verticalCenter

        Text {
            anchors.centerIn: parent
            text: Math.min(Notifs.unread, 9)
            color: Theme.c.onPrimary
            font.family: Theme.font.mono
            font.pixelSize: 10
            font.bold: true
        }
    }

    Icon {
        visible: Settings.dnd
        text: "do_not_disturb_on"
        color: Theme.c.tertiary
        anchors.verticalCenter: parent.verticalCenter
        rightPadding: 6
    }
}
