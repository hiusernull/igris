import QtQuick
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        width: parent.width
        card: true
        icon: "do_not_disturb_on"
        title: "Do not disturb"
        detail: "Critical notifications still show"
        interactive: false

        Switch {
            checked: Settings.dnd
            onToggled: value => Settings.dnd = value
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "volume_up"
        title: "Allow notifications to play sounds"
        interactive: false

        Switch {
            checked: Settings.sounds
            onToggled: value => Settings.sounds = value
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "timer"
        title: "Popup time"
        interactive: false

        Stepper {
            value: Settings.notificationSeconds
            from: 1
            to: 30
            suffix: " s"
            onMoved: v => Settings.notificationSeconds = v
        }
    }

    Label {
        visible: Settings.senders.length > 0
        topPadding: 8
        bottomPadding: 4
        text: "Notifications from apps and other senders"
        font.weight: Font.DemiBold
    }

    Repeater {
        model: Settings.senders.slice().sort((a, b) => a.localeCompare(b))

        Entry {
            id: sender

            required property string modelData

            width: parent.width
            card: true
            icon: "notifications"
            title: modelData
            detail: Settings.muted.includes(modelData) ? "Off" : "On: banners, sounds"
            interactive: false

            Switch {
                checked: !Settings.muted.includes(sender.modelData)
                onToggled: value => Settings.muted = value ? Settings.muted.filter(a => a !== sender.modelData) : Settings.muted.concat([sender.modelData])
            }
        }
    }
}
