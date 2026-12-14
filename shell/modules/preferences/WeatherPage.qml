import QtQuick
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        width: parent.width
        card: true
        icon: "partly_cloudy_day"
        title: "Weather in the dashboard"
        detail: "From wttr.in, at most every 30 minutes"
        interactive: false

        Switch {
            checked: Settings.weather
            onToggled: value => Settings.weather = value
        }
    }

    Folder {
        width: parent.width
        visible: Settings.weather
        icon: "location_on"
        title: "Location"
        value: Settings.weatherLocation
        fallback: "Detected from your connection"
        onSaved: text => Settings.weatherLocation = text
    }
}
