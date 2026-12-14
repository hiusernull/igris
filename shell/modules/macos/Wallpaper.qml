import QtQuick
import qs.components
import qs.services
import qs.theme
import qs.modules.preferences as Pages

Column {
    spacing: 10

    Row {
        width: parent.width
        spacing: 12
        Repeater {
            model: [["Dune", "dune"], ["Coastal", "coast"]]
            Column {
                id: sample
                required property var modelData
                width: (parent.width - 12) / 2
                spacing: 5
                Rectangle {
                    width: parent.width
                    height: Math.min(166, width * 0.6)
                    radius: 14
                    color: Theme.macCard
                    border.width: 2
                    border.color: Theme.wallpaper.endsWith("/" + sample.modelData[1] + ".jpg") ? Theme.macAccent : hit.containsMouse ? Theme.c.onSurfaceVariant : Theme.stroke
                    Image {
                        anchors.fill: parent
                        anchors.margins: 7
                        source: Qt.resolvedUrl("../../assets/" + sample.modelData[1] + ".jpg")
                        sourceSize.width: 520
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        clip: true
                    }
                    MouseArea {
                        id: hit
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: Mac.backdrop(sample.modelData[1])
                    }
                }
                Label { anchors.horizontalCenter: parent.horizontalCenter; text: sample.modelData[0] }
            }
        }
    }

    Entry {
        width: parent.width
        card: true
        title: "Choose a picture"
        detail: Theme.wallpaper.split("/").pop() || "Browse your wallpapers"
        icon: "wallpaper"
        onClicked: Panels.toggle("walls")
        Icon { name: "chevron_right" }
    }

    Pages.Folder {
        width: parent.width
        icon: "folder"
        title: "Wallpaper folder"
        value: Settings.wallpaperDir
        fallback: Settings.wallpapers
        onSaved: text => Settings.wallpaperDir = text
    }

    Entry {
        width: parent.width
        card: true
        icon: "autorenew"
        title: "Change picture"
        detail: "Select a random picture from the folder."
        interactive: false
        Stepper {
            value: Settings.wallpaperMinutes
            from: 0
            to: 240
            step: 15
            suffix: " min"
            zero: "Never"
            onMoved: v => Settings.wallpaperMinutes = v
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "lock"
        title: "Lock Screen"
        onClicked: Panels.settings("personalization/Lock screen")
        Icon { name: "chevron_right" }
    }
}
