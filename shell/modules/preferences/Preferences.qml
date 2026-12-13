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
            anchors.horizontalCenter: parent.horizontalCenter
            width: 560
            height: Math.min(parent.height, column.implicitHeight + Theme.size.pad * 2)
            focus: true

            Flickable {
                anchors.fill: parent
                anchors.margins: Theme.size.pad
                contentHeight: column.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: column

                    width: parent.width
                    spacing: 2

                    Header {
                        width: parent.width
                        title: "Settings"
                        detail: Settings.dir + "/settings.json"
                    }

                    Section {
                        text: "Appearance"
                    }

                    Entry {
                        width: parent.width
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
                        icon: "animation"
                        title: "Animations"
                        detail: "Turning them off saves a little CPU"
                        interactive: false

                        Switch {
                            checked: Settings.animations
                            onToggled: value => Settings.animations = value
                        }
                    }

                    Entry {
                        width: parent.width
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
                        icon: "calendar_today"
                        title: "Date in bar"
                        interactive: false

                        Switch {
                            checked: Settings.showDate
                            onToggled: value => Settings.showDate = value
                        }
                    }

                    Entry {
                        width: parent.width
                        icon: "vertical_align_bottom"
                        title: "Bar at the bottom"
                        detail: "Panels open above it, like a taskbar"
                        interactive: false

                        Switch {
                            checked: Settings.barBottom
                            onToggled: value => Settings.barBottom = value
                        }
                    }

                    Entry {
                        width: parent.width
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

                    Section {
                        text: "Power"
                    }

                    Entry {
                        width: parent.width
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
                        icon: "lock_clock"
                        title: "Lock before sleep"
                        detail: "Lid, suspend key or systemctl"
                        interactive: false

                        Switch {
                            checked: Settings.lockOnSleep
                            onToggled: value => Settings.lockOnSleep = value
                        }
                    }

                    Section {
                        text: "Notifications"
                    }

                    Entry {
                        width: parent.width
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

                    Section {
                        text: "Launcher"
                    }

                    Entry {
                        width: parent.width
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

                    Section {
                        text: "Weather"
                    }

                    Entry {
                        width: parent.width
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

                    Section {
                        text: "Folders"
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

                    Folder {
                        width: parent.width
                        icon: "screenshot_monitor"
                        title: "Screenshots"
                        value: Settings.screenshotDir
                        fallback: Settings.screenshots
                        onSaved: text => Settings.screenshotDir = text
                    }
                }
            }
        }
    }
}
