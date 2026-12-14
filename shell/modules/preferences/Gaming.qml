import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.fluent ? 3 : 6

    Label {
        bottomPadding: 4
        text: "Game Mode"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "sports_esports"
        title: "Game Mode"
        detail: "Turns on Do not disturb and the best performance power mode while you play"
        interactive: false

        Switch {
            checked: Settings.gameMode
            onToggled: value => Games.play(value)
        }
    }

    Label {
        topPadding: 14
        bottomPadding: 4
        text: "Captures"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "folder"
        title: "Captures location"
        detail: Settings.videos
        interactive: false

        Button {
            text: "Open folder"
            onClicked: Quickshell.execDetached(["xdg-open", Settings.videos])
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "videocam"
        title: Record.active ? "Recording " + Record.elapsed : "Record what happened"
        detail: "Records the whole screen, also with Win+Alt+R"
        interactive: false

        Button {
            text: Record.active ? "Stop" : "Start recording"
            active: !Record.active
            onClicked: Record.toggle("screen")
        }
    }
}
