import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        width: parent.width
        card: true
        icon: "schedule"
        title: "24-hour clock"
        interactive: false

        Switch {
            checked: Settings.clock24
            onToggled: value => Settings.clock24 = value
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "calendar_today"
        title: Theme.mac ? "Show date in menu bar" : "Date in bar"
        interactive: false

        Switch {
            checked: Settings.showDate
            onToggled: value => Settings.showDate = value
        }
    }

    Label {
        topPadding: 14
        bottomPadding: 4
        text: "Regional format"
        font.weight: Font.DemiBold
    }

    Entry {
        id: shortDate

        readonly property var formats: ["dd.MM.yyyy", "MM/dd/yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "d MMM yyyy"].concat(Theme.mac ? ["ddd MMM d"] : [])

        width: parent.width
        card: true
        icon: "calendar_today"
        title: "Short date"
        detail: Qt.formatDate(new Date(), Settings.dateFormat)
        interactive: false

        Choice {
            options: shortDate.formats.map(f => Qt.formatDate(new Date(), f))
            current: shortDate.formats.indexOf(Settings.dateFormat)
            onPicked: index => Settings.dateFormat = shortDate.formats[index]
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "calendar_today"
        title: "First day of week"
        interactive: false

        Choice {
            options: ["Sunday", "Monday", "Saturday"]
            current: [0, 1, 6].indexOf(Settings.weekStart)
            onPicked: index => Settings.weekStart = [0, 1, 6][index]
        }
    }
}
