import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        visible: Theme.mac && Settings.weather
        onVisibleChanged: if (visible) Weather.refresh()
        width: parent.width
        card: true
        icon: Weather.ready ? Weather.icon : "cloud_off"
        title: Weather.ready ? Weather.place + "   " + Weather.temperature + "°C" : "Forecast unavailable"
        detail: Weather.ready ? Weather.condition : "Check your connection and location."
        interactive: false
        Button {
            text: Weather.ready ? "Forecast" : "Retry"
            onClicked: Weather.ready ? Panels.toggle("weather") : Weather.refresh()
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "partly_cloudy_day"
        title: Theme.mac ? "Weather in Notification Center" : "Weather in the dashboard"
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
