import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    spacing: 6

    Entry {
        width: root.width
        card: true
        icon: "wallpaper"
        title: "Personalize your lock screen"
        detail: "The lock screen uses your desktop background"
        onClicked: Panels.toggle("walls")

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "partly_cloudy_day"
        title: "Lock screen status"
        detail: "Show the weather under the clock"
        interactive: false

        Switch {
            checked: Settings.lockWeather
            onToggled: value => Settings.lockWeather = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "notifications"
        title: "Notification count"
        detail: "Show how many notifications are waiting"
        interactive: false

        Switch {
            checked: Settings.lockStatus
            onToggled: value => Settings.lockStatus = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "music_note"
        title: "Media controls"
        detail: "Play, pause and skip from the lock screen"
        interactive: false

        Switch {
            checked: Settings.lockMedia
            onToggled: value => Settings.lockMedia = value
        }
    }

    Label {
        topPadding: 14
        bottomPadding: 4
        text: "Related settings"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "schedule"
        title: "Screen timeout"
        detail: "Lock after " + Settings.lockMinutes + " minutes, turn the screen off after " + Settings.screenOffMinutes
        onClicked: Panels.settings("power")

        Icon {
            name: "chevron_right"
            size: 16
        }
    }
}
