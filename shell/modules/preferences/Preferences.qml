import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "preferences"
    dim: true

    content: FocusScope {
        focus: true

        Panel {
            id: window

            property string page: "themes"
            readonly property var pages: [
                {
                    key: "themes",
                    name: "Themes",
                    icon: "style"
                },
                {
                    key: "personalization",
                    name: "Personalization",
                    icon: "palette"
                },
                {
                    key: "display",
                    name: "Display",
                    icon: "desktop_windows"
                },
                {
                    key: "time",
                    name: "Time & clock",
                    icon: "schedule"
                },
                {
                    key: "power",
                    name: "Power & lock",
                    icon: "battery_full"
                },
                {
                    key: "notifications",
                    name: "Notifications",
                    icon: "notifications"
                },
                {
                    key: "apps",
                    name: "Apps",
                    icon: "apps"
                },
                {
                    key: "weather",
                    name: "Weather",
                    icon: "partly_cloudy_day"
                },
                {
                    key: "storage",
                    name: "Storage",
                    icon: "folder"
                },
                {
                    key: "about",
                    name: "About",
                    icon: "info"
                }
            ]

            anchors.centerIn: parent
            width: Math.min(parent.width, 1000)
            height: Math.min(parent.height, 680)
            focus: true
            Keys.onUpPressed: page = pages[Math.max(0, pages.findIndex(p => p.key === page) - 1)].key
            Keys.onDownPressed: page = pages[Math.min(pages.length - 1, pages.findIndex(p => p.key === page) + 1)].key

            Rectangle {
                id: sidebar

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: 260
                radius: Theme.size.radius + 6
                color: Theme.c.surfaceContainer

                Column {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 2

                    Row {
                        spacing: 12
                        bottomPadding: 18
                        topPadding: 6
                        leftPadding: 4

                        Rectangle {
                            width: 44
                            height: 44
                            radius: 22
                            color: Theme.c.primaryContainer

                            Icon {
                                anchors.centerIn: parent
                                text: "person"
                                size: 26
                                fill: 1
                                color: Theme.c.onPrimaryContainer
                            }
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter

                            Label {
                                text: Quickshell.env("USER") ?? ""
                                font.weight: Font.DemiBold
                            }

                            Label {
                                text: "Local account"
                                font.pixelSize: Theme.font.small
                                color: Theme.c.onSurfaceVariant
                            }
                        }
                    }

                    Repeater {
                        model: window.pages

                        Rectangle {
                            id: item

                            required property var modelData
                            readonly property bool chosen: window.page === modelData.key

                            width: parent.width
                            height: 40
                            radius: 6
                            color: chosen ? Theme.alpha(Theme.c.onSurface, 0.09) : itemArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                            Rectangle {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: item.chosen ? 18 : 0
                                radius: 2
                                color: Theme.c.primary

                                Behavior on height {
                                    NumberAnimation {
                                        duration: Theme.anim.fast
                                    }
                                }
                            }

                            Row {
                                anchors.left: parent.left
                                anchors.leftMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 14

                                Icon {
                                    text: item.modelData.icon
                                    size: 20
                                    fill: item.chosen ? 1 : 0
                                    color: item.chosen ? Theme.c.primary : Theme.c.onSurface
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: item.modelData.name
                                    font.weight: item.chosen ? Font.DemiBold : Font.Normal
                                }
                            }

                            MouseArea {
                                id: itemArea

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: window.page = item.modelData.key
                            }
                        }
                    }
                }
            }

            Item {
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: sidebar.right
                anchors.right: parent.right
                anchors.margins: 28
                anchors.rightMargin: 20

                Label {
                    id: heading

                    text: window.pages.find(p => p.key === window.page)?.name ?? ""
                    font.pixelSize: 28
                    font.weight: Font.DemiBold
                }

                Button {
                    anchors.right: parent.right
                    anchors.verticalCenter: heading.verticalCenter
                    icon: "close"
                    onClicked: Panels.close()
                }

                Flickable {
                    anchors.top: heading.bottom
                    anchors.topMargin: 20
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    contentHeight: column.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: column

                        width: parent.width
                        spacing: 6

                        Column {
                            width: parent.width
                            spacing: 10
                            visible: window.page === "themes"

                            Label {
                                text: "Desktop layout"
                                font.pixelSize: Theme.font.title
                                font.weight: Font.DemiBold
                            }

                            Flow {
                                width: parent.width
                                spacing: 12

                                Preview {
                                    title: "Taskbar"
                                    detail: "Windows 11 style, everything at the bottom"
                                    chosen: Settings.layout === "taskbar"
                                    onPicked: Settings.layout = "taskbar"

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        width: parent.width
                                        height: 14
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)

                                        Row {
                                            anchors.centerIn: parent
                                            spacing: 4

                                            Repeater {
                                                model: 6

                                                Rectangle {
                                                    width: 8
                                                    height: 8
                                                    radius: 2
                                                    color: index === 0 ? Theme.c.primary : Theme.c.onSurfaceVariant
                                                }
                                            }
                                        }

                                        Row {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 3

                                            Repeater {
                                                model: 3

                                                Rectangle {
                                                    width: 14
                                                    height: 8
                                                    radius: 2
                                                    color: Theme.alpha(Theme.c.onSurface, 0.15)
                                                }
                                            }
                                        }
                                    }

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 18
                                        width: 90
                                        height: 70
                                        radius: 5
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)
                                        border.width: 1
                                        border.color: Theme.alpha(Theme.c.outlineVariant, 0.8)
                                        opacity: 0.9
                                    }
                                }

                                Preview {
                                    title: "Dock"
                                    detail: "Thin top bar and a floating dock"
                                    chosen: Settings.layout === "dock"
                                    onPicked: Settings.layout = "dock"

                                    Rectangle {
                                        width: parent.width
                                        height: 9
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)

                                        Rectangle {
                                            x: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 6
                                            height: 5
                                            radius: 2
                                            color: Theme.c.primary
                                        }

                                        Row {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 3

                                            Repeater {
                                                model: 5

                                                Rectangle {
                                                    width: 4
                                                    height: 4
                                                    radius: 2
                                                    color: Theme.c.onSurfaceVariant
                                                }
                                            }
                                        }
                                    }

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 6
                                        width: dockIcons.width + 10
                                        height: 16
                                        radius: 6
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.9)
                                        border.width: 1
                                        border.color: Theme.alpha(Theme.c.outlineVariant, 0.8)

                                        Row {
                                            id: dockIcons

                                            anchors.centerIn: parent
                                            spacing: 4

                                            Repeater {
                                                model: 7

                                                Rectangle {
                                                    width: 9
                                                    height: 9
                                                    radius: 3
                                                    color: [Theme.c.primary, Theme.c.tertiary, Theme.c.secondary][index % 3]
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Entry {
                                visible: Settings.layout === "taskbar"
                                width: parent.width
                                card: true
                                icon: "vertical_align_bottom"
                                title: "Taskbar at the bottom"
                                detail: "Off puts it at the top"
                                interactive: false

                                Switch {
                                    checked: Settings.barBottom
                                    onToggled: value => Settings.barBottom = value
                                }
                            }

                            Label {
                                text: "Start menu"
                                font.pixelSize: Theme.font.title
                                font.weight: Font.DemiBold
                                topPadding: 8
                            }

                            Flow {
                                width: parent.width
                                spacing: 12

                                Repeater {
                                    model: [
                                        {
                                            key: "fluent",
                                            title: "Fluent",
                                            detail: "Pinned apps and Recommended files"
                                        },
                                        {
                                            key: "igris",
                                            title: "Compact",
                                            detail: "Pinned apps and a quick footer"
                                        }
                                    ]

                                    Preview {
                                        id: startCard

                                        required property var modelData

                                        title: modelData.title
                                        detail: modelData.detail
                                        chosen: Settings.startStyle === modelData.key
                                        onPicked: Settings.startStyle = modelData.key

                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: startCard.modelData.key === "fluent" ? 130 : 110
                                            height: 112
                                            radius: startCard.modelData.key === "fluent" ? 4 : 10
                                            color: Theme.alpha(Theme.c.surfaceContainer, 0.96)
                                            border.width: 1
                                            border.color: Theme.alpha(Theme.c.outlineVariant, 0.8)

                                            Rectangle {
                                                x: 8
                                                y: 7
                                                width: parent.width - 16
                                                height: 9
                                                radius: 4
                                                color: Theme.alpha(Theme.c.onSurface, 0.1)
                                            }

                                            Grid {
                                                x: 10
                                                y: 24
                                                columns: 6
                                                spacing: 5

                                                Repeater {
                                                    model: 12

                                                    Rectangle {
                                                        width: startCard.modelData.key === "fluent" ? 14 : 11
                                                        height: width
                                                        radius: 3
                                                        color: [Theme.c.primary, Theme.c.tertiary, Theme.c.secondary, Theme.c.error][index % 4]
                                                        opacity: 0.85
                                                    }
                                                }
                                            }

                                            Column {
                                                visible: startCard.modelData.key === "fluent"
                                                x: 10
                                                y: 68
                                                spacing: 4

                                                Repeater {
                                                    model: 3

                                                    Rectangle {
                                                        width: 70 - index * 12
                                                        height: 5
                                                        radius: 2
                                                        color: Theme.alpha(Theme.c.onSurface, 0.18)
                                                    }
                                                }
                                            }

                                            Rectangle {
                                                anchors.bottom: parent.bottom
                                                width: parent.width
                                                height: 16
                                                radius: parent.radius
                                                color: Theme.alpha(Theme.c.onSurface, 0.06)
                                            }
                                        }
                                    }
                                }
                            }

                            Label {
                                text: "Colors"
                                font.pixelSize: Theme.font.title
                                font.weight: Font.DemiBold
                                topPadding: 8
                            }

                            Flow {
                                width: parent.width
                                spacing: 12

                                Repeater {
                                    model: [
                                        {
                                            key: "dark",
                                            title: "Dark",
                                            detail: "Easy on the eyes at night",
                                            back: "#16181d",
                                            front: "#262a33",
                                            ink: "#e6e8ee"
                                        },
                                        {
                                            key: "light",
                                            title: "Light",
                                            detail: "Bright and clean",
                                            back: "#eef0f4",
                                            front: "#ffffff",
                                            ink: "#1b1d22"
                                        }
                                    ]

                                    Preview {
                                        id: modeCard

                                        required property var modelData

                                        title: modelData.title
                                        detail: modelData.detail
                                        chosen: Theme.mode === modelData.key
                                        onPicked: Quickshell.execDetached(["igris", "mode", modelData.key])

                                        Rectangle {
                                            anchors.fill: parent
                                            color: modeCard.modelData.back

                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: 140
                                                height: 80
                                                radius: 8
                                                color: modeCard.modelData.front

                                                Column {
                                                    x: 12
                                                    y: 14
                                                    spacing: 7

                                                    Rectangle {
                                                        width: 80
                                                        height: 7
                                                        radius: 3
                                                        color: modeCard.modelData.ink
                                                    }

                                                    Rectangle {
                                                        width: 110
                                                        height: 5
                                                        radius: 2
                                                        color: modeCard.modelData.ink
                                                        opacity: 0.4
                                                    }

                                                    Rectangle {
                                                        width: 40
                                                        height: 14
                                                        radius: 7
                                                        color: Theme.c.primary
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "personalization"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "dark_mode"
                                title: "Dark mode"
                                interactive: false

                                Switch {
                                    checked: Theme.mode === "dark"
                                    onToggled: value => Quickshell.execDetached(["igris", "mode", value ? "dark" : "light"])
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "palette"
                                title: "Accent"
                                detail: "Or follow the wallpaper"
                                interactive: false

                                Row {
                                    spacing: 6

                                    Repeater {
                                        model: ["#e5484d", "#f76b15", "#ffc53d", "#46a758", "#12a594", "#0090ff", "#6e56cf", "#d6409f"]

                                        Rectangle {
                                            required property string modelData

                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 22
                                            height: 22
                                            radius: 11
                                            color: modelData
                                            border.width: swatch.containsMouse ? 2 : 0
                                            border.color: Theme.c.onSurface

                                            MouseArea {
                                                id: swatch

                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Quickshell.execDetached(["igris", "color", parent.modelData])
                                            }
                                        }
                                    }

                                    Button {
                                        visible: Theme.wallpaper !== ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        icon: "image"
                                        onClicked: Quickshell.execDetached(["igris", "wall", Theme.wallpaper])
                                    }
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "animation"
                                title: "Animations"
                                detail: "Turning them off saves a little CPU"
                                interactive: false

                                Switch {
                                    checked: Settings.animations
                                    onToggled: value => Settings.animations = value
                                }
                            }

                            Folder {
                                width: parent.width
                                icon: "wallpaper"
                                title: "Wallpapers"
                                value: Settings.wallpaperDir
                                fallback: Settings.wallpapers
                                onSaved: text => Settings.wallpaperDir = text
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "autorenew"
                                title: "Change wallpaper every"
                                detail: "A random image from the folder"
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
                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "display"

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
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "time"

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
                                title: "Date in bar"
                                interactive: false

                                Switch {
                                    checked: Settings.showDate
                                    onToggled: value => Settings.showDate = value
                                }
                            }
                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "power"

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
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "notifications"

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
                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "apps"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "format_list_numbered"
                                title: "Results"
                                interactive: false

                                Stepper {
                                    value: Settings.launcherResults
                                    from: 3
                                    to: 15
                                    onMoved: v => Settings.launcherResults = v
                                }
                            }

                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "weather"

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
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "storage"

                            Folder {
                                width: parent.width
                                icon: "screenshot_monitor"
                                title: "Screenshots"
                                value: Settings.screenshotDir
                                fallback: Settings.screenshots
                                onSaved: text => Settings.screenshotDir = text
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "about"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "cloud"
                                title: "igris"
                                detail: "A light sway desktop. Quickshell draws the shell, the igris tool themes everything."
                                interactive: false
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "description"
                                title: "Settings file"
                                detail: Settings.dir + "/settings.json"
                                interactive: false
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "keyboard"
                                title: "Keyboard shortcuts"
                                detail: "Every key binding, also with Super+F1"
                                onClicked: Panels.toggle("keys")

                                Icon {
                                    text: "chevron_right"
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "health_and_safety"
                                title: "Check the system"
                                detail: "Runs igris doctor in a terminal"
                                onClicked: Quickshell.execDetached(["sh", "-c", "footclient -H igris doctor || foot -H igris doctor"])

                                Icon {
                                    text: "chevron_right"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
