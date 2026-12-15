import QtQuick
import Qt.labs.folderlistmodel
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property bool photos: false
    property bool choosing: false
    readonly property bool showing: Settings.lockWallpaper !== "" || (Theme.mac && choosing)

    spacing: Theme.fluent ? 3 : 6

    Entry {
        width: root.width
        card: true
        icon: "wallpaper"
        title: "Personalize your lock screen"
        detail: Settings.lockWallpaper ? "A picture of its own" : "The same picture as the desktop"
        interactive: false

        Choice {
            options: ["Same as desktop", "Picture"]
            current: root.showing ? 1 : 0
            onPicked: index => {
                root.choosing = index === 1;
                Settings.lockWallpaper = index === 0 ? "" : Settings.lockWallpaper || Theme.wallpaper;
            }
        }
    }

    Row {
        visible: root.showing
        spacing: 4

        Button {
            text: "Wallpapers"
            active: !root.photos
            onClicked: root.photos = false
        }

        Button {
            text: "Pictures"
            active: root.photos
            onClicked: root.photos = true
        }
    }

    Rectangle {
        visible: root.showing
        width: root.width
        height: 112
        radius: Theme.size.radius
        color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Label {
            visible: Theme.mac && !pictures.count
            anchors.centerIn: parent
            text: "No pictures in this folder"
            color: Theme.c.onSurfaceVariant
        }

        ListView {
            id: pictures
            anchors.fill: parent
            anchors.margins: 8
            orientation: ListView.Horizontal
            spacing: Theme.fluent ? 3 : 6
            clip: true
            cacheBuffer: 0
            boundsBehavior: Flickable.StopAtBounds
            model: FolderListModel {
                folder: !root.showing ? "" : "file://" + (root.photos ? Settings.home + "/Pictures" : Settings.wallpapers)
                nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
                showDirs: false
                sortField: FolderListModel.Name
            }

            delegate: Item {
                id: shot

                required property string filePath

                width: 160
                height: 96

                ClippingRectangle {
                    anchors.fill: parent
                    radius: Theme.size.control
                    color: Theme.c.surfaceContainerHigh

                    Image {
                        Component.onCompleted: if (Theme.mac) parent = shot
                        anchors.margins: Theme.mac ? 4 : 0
                        clip: Theme.mac
                        anchors.fill: parent
                        source: "file://" + shot.filePath
                        sourceSize.width: 240
                        sourceSize.height: 150
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: Theme.size.control
                    color: "transparent"
                    border.width: Settings.lockWallpaper === shot.filePath ? 3 : pick.containsMouse ? 1 : 0
                    border.color: Theme.c.primary
                }

                MouseArea {
                    id: pick

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Settings.lockWallpaper = shot.filePath
                }
            }
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "partly_cloudy_day"
        title: Theme.mac ? "Weather" : "Lock screen status"
        detail: Theme.mac && !Settings.weather ? "Enable Weather to show the forecast on the lock screen." : "Show the weather under the clock"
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
        detail: (Settings.lockMinutes ? "Lock after " + Settings.lockMinutes + " min" : "No automatic lock")
            + (Settings.lockOnly || !Settings.screenOffMinutes ? " · Screen stays on" : " · Screen off after " + Settings.screenOffMinutes + " min")
        onClicked: Panels.settings("power")

        Icon {
            name: "chevron_right"
            size: 16
        }
    }
}
