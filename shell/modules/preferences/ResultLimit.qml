import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    spacing: 6

    Entry {
        width: parent.width
        card: true
        icon: "format_list_numbered"
        title: Theme.mac ? "Spotlight results" : "Results"
        interactive: false

        Stepper {
            value: Settings.launcherResults
            from: 3
            to: 15
            onMoved: v => Settings.launcherResults = v
        }
    }
}
