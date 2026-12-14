import QtQuick
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        width: parent.width
        card: true
        icon: "lock_clock"
        title: "Lock after"
        interactive: false

        Stepper {
            value: Settings.lockMinutes
            from: 0
            to: 120
            suffix: " min"
            zero: "Never"
            onMoved: v => Settings.lockMinutes = v
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "desktop_access_disabled"
        title: "Screen off after"
        interactive: false

        Stepper {
            value: Settings.screenOffMinutes
            from: 0
            to: 120
            suffix: " min"
            zero: "Never"
            onMoved: v => Settings.screenOffMinutes = v
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "bedtime"
        title: "Suspend after"
        detail: "Only on battery"
        interactive: false

        Stepper {
            value: Settings.suspendMinutes
            from: 0
            to: 120
            suffix: " min"
            zero: "Never"
            onMoved: v => Settings.suspendMinutes = v
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "lock_clock"
        title: "Lock before sleep"
        detail: "Lid, suspend key or systemctl"
        interactive: false

        Switch {
            checked: Settings.lockOnSleep
            onToggled: value => Settings.lockOnSleep = value
        }
    }
}
