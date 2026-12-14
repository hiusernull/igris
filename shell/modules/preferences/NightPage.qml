import QtQuick
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        width: parent.width
        card: true
        icon: "nightlight"
        title: "Night light"
        interactive: false

        Switch {
            checked: Settings.night
            onToggled: value => Settings.night = value
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "schedule"
        title: "Only at night"
        detail: "Warm from 19:30 to 07:00, fading over 30 minutes"
        interactive: false

        Switch {
            checked: Settings.nightScheduled
            onToggled: value => Settings.nightScheduled = value
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "thermostat"
        title: "Night temperature"
        interactive: false

        Stepper {
            value: Settings.nightTemperature
            from: 2500
            to: 6000
            step: 250
            suffix: " K"
            onMoved: v => Settings.nightTemperature = v
        }
    }
}
