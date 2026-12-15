import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

PanelWindow {
    id: bar

    required property ShellScreen modelData
    readonly property string outputName: modelData?.name ?? ""
    readonly property int margin: width < 600 ? 6 : 10
    readonly property int gap: width < 600 ? 4 : 7
    readonly property bool compact: width < 700
    readonly property bool narrow: width < 500
    readonly property var activeWindow: I3.focusedMonitor?.name === outputName ? ToplevelManager.activeToplevel : null

    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.size.bar
    exclusiveZone: implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top
    mask: Region {
        Region { item: leadingGroup }
        Region { item: time; radius: time.radius }
        Region { item: trailingGroup }
    }

    Component.onCompleted: ++Keyboard.users
    Component.onDestruction: --Keyboard.users

    IdleInhibitor {
        window: bar
        enabled: Display.awake && bar.modelData === Quickshell.screens[0]
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    component Caption: Label {
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        font.pixelSize: Math.min(16, Theme.font.body)
        font.weight: Font.Medium
    }

    component Rule: Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 14
        color: Theme.alpha(Theme.c.onSurface, 0.22)
    }

    Row {
        id: leadingGroup

        x: bar.margin
        y: 7
        spacing: bar.gap

        HyprButton {
            id: launcher

            title: "Application launcher"
            panel: "launcher"
            alternate: () => Panels.toggle("preferences")
            wheelAction: direction => spaces.scroll(direction)

            Grid {
                anchors.centerIn: parent
                columns: 2
                spacing: 2

                Repeater {
                    model: 4

                    Rectangle {
                        required property int index
                        width: 7
                        height: 7
                        radius: index === 1 ? 4 : 2
                        color: index === 1 ? Theme.c.tertiary : Theme.c.primary
                    }
                }
            }
        }

        HyprWorkspaces {
            id: spaces

            output: bar.outputName
            count: bar.width < 390 ? 1 : bar.compact ? 3 : 5
        }

        HyprIsland {
            readonly property int room: time.x - leadingGroup.x - launcher.width - spaces.width - 3 * bar.gap

            width: Math.max(0, Math.min(room, 320, Math.ceil(titleMetrics.advanceWidth) + 26))
            visible: Settings.hyprTitle && room >= 100 && !!windowTitle.text

            TextMetrics {
                id: titleMetrics

                font: windowTitle.font
                text: windowTitle.text
            }

            Caption {
                id: windowTitle

                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.max(0, parent.width - 26)
                text: (bar.activeWindow?.title || bar.activeWindow?.appId || "").replace(/[\r\n]+/g, " ")
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    HyprButton {
        id: time

        anchors.horizontalCenter: parent.horizontalCenter
        y: 7
        width: timeRow.implicitWidth + (bar.narrow ? 16 : 26)
        title: Qt.formatDate(clock.date, "dddd, d MMMM yyyy") + ", " + hour.text
        panel: "center"
        alternate: () => Panels.settings("time")
        middle: () => Settings.dnd = !Settings.dnd

        Row {
            id: timeRow

            anchors.centerIn: parent
            spacing: 9

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                visible: !bar.narrow
                name: Settings.dnd ? "notifications_off" : Notifs.unread ? "notifications_unread" : "schedule"
                size: 17
                color: Theme.c.primary
            }

            Caption {
                id: hour

                text: Qt.formatTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                font.family: Theme.font.mono
                font.weight: Font.Bold
                font.pixelSize: bar.narrow ? 12 : Math.min(16, Theme.font.body + 1)
            }

            Rule { visible: date.visible }

            Caption {
                id: date

                visible: Settings.showDate && !bar.compact
                text: Qt.formatDate(clock.date, "ddd, MMM d")
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    Row {
        id: trailingGroup

        anchors.right: parent.right
        anchors.rightMargin: bar.margin
        y: 7
        spacing: bar.gap

        HyprButton {
            readonly property int room: bar.width - bar.margin - controls.width - time.x - time.width - 2 * bar.gap

            visible: Settings.hyprMedia && room >= 120 && !!Media.player
            width: Math.max(0, Math.min(room, 250, Math.ceil(songMetrics.advanceWidth) + 52))
            title: Media.title + " · " + Media.artist
            onActivated: Media.player?.canTogglePlaying ? Media.player.togglePlaying() : Panels.toggle("dashboard")
            alternate: () => Panels.toggle("dashboard")

            Icon {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                name: !Media.player?.canTogglePlaying ? "music_note" : Media.live ? "pause" : "play_arrow"
                size: 18
                fill: 1
                color: Theme.c.primary
            }

            TextMetrics {
                id: songMetrics

                font: song.font
                text: song.text
            }

            Caption {
                id: song

                x: 37
                width: Math.max(0, parent.width - 52)
                text: Media.title.replace(/[\r\n]+/g, " ")
            }
        }

        Row {
            id: controls

            readonly property int room: time.x - bar.margin - 2 * bar.gap - (capture.visible ? capture.width + bar.gap : 0) - (privacy.visible ? privacy.width + bar.gap : 0)
            readonly property int spare: room - (Power.present && !bar.compact ? 29 : 0)
            spacing: bar.gap

            HyprButton {
                id: capture

                visible: Record.active
                title: "Stop recording"
                glyph: "stop_circle"
                ink: Theme.c.error
                onActivated: Record.stop()
            }

            HyprButton {
                id: privacy

                visible: !bar.narrow && (Audio.sharing || Audio.listening)
                title: Audio.sharing ? "Screen sharing" : "Microphone activity"
                glyph: Audio.sharing ? "screen_share" : Audio.micMuted ? "mic_off" : "mic"
                ink: Theme.c.error
                onActivated: Panels.settings("privacy")
            }

            HyprButton {
                visible: controls.spare >= 246 && Keyboard.known && Keyboard.names.length > 1
                title: Keyboard.layout
                onActivated: Keyboard.next()
                alternate: () => Panels.settings("time")

                Caption {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Keyboard.short
                    font.pixelSize: Math.min(13, Theme.font.body)
                }
            }

            HyprButton {
                title: "Quick controls · " + Net.label
                panel: "dashboard"
                width: indicators.implicitWidth + (bar.compact ? 20 : 26)
                wheelAction: direction => Audio.step(direction * 0.05)
                middle: () => Audio.ready ? Audio.toggleMute() : Panels.settings("sound")
                alternate: () => Panels.toggle("preferences")

                Row {
                    id: indicators

                    anchors.centerIn: parent
                    spacing: bar.compact ? 8 : 11

                    Icon {
                        visible: !bar.narrow
                        anchors.verticalCenter: parent.verticalCenter
                        size: 18
                        name: Net.icon
                    }

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: Audio.icon
                        size: 18
                    }

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Power.present && !bar.compact
                        spacing: 5

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: Power.icon
                            size: 18
                            rotation: 90
                            fill: 1
                            color: Power.low ? Theme.c.error : Theme.c.onSurface
                        }

                        Caption {
                            visible: controls.spare >= 298
                            text: Math.round(Power.level * 100) + "%"
                            color: Power.low ? Theme.c.error : Theme.c.onSurface
                        }
                    }

                    Rule { visible: tune.visible }

                    Icon {
                        id: tune

                        anchors.verticalCenter: parent.verticalCenter
                        visible: controls.spare >= 191
                        name: "tune"
                        color: Theme.c.primary
                        size: 18
                    }
                }
            }

            HyprIsland {
                width: actions.implicitWidth + 8

                Row {
                    id: actions

                    anchors.centerIn: parent
                    spacing: 3

                    HyprButton {
                        visible: controls.spare >= 150
                        embedded: true
                        title: "Settings"
                        glyph: "settings"
                        panel: "preferences"
                    }

                    HyprButton {
                        embedded: true
                        title: "Session"
                        glyph: "power_settings_new"
                        panel: "session"
                        ink: Theme.c.primary
                    }
                }
            }
        }
    }
}
