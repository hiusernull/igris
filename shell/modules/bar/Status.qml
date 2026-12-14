import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

Row {
    id: status

    required property var window
    property bool compact: false
    property bool clock: true
    readonly property bool grouped: Theme.fluent

    spacing: 2


    Slot {
        visible: Record.active
        open: true
        onClicked: Record.stop()

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "stop_circle"
                fill: 1
                color: Theme.c.error
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Record.elapsed
                font.family: Theme.font.mono
            }
        }
    }

    Slot {
        visible: Media.player !== null && Media.playing
        onClicked: Media.player.togglePlaying()
        onRightClicked: Panels.toggle("dashboard")
        onScrolled: delta => delta > 0 ? Media.player.previous() : Media.player.next()

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "music_note"
            color: Theme.c.primary
        }
    }

    Tray {
        anchors.verticalCenter: parent.verticalCenter
        window: status.window
    }

    Slot {
        visible: Theme.fluent ? Keyboard.known && Keyboard.names.length > 1 : true
        open: Panels.open === "layouts"
        onClicked: Panels.toggle("layouts")
        onRightClicked: Keyboard.next()

        Label {
            visible: !Theme.fluent
            anchors.verticalCenter: parent.verticalCenter
            text: Keyboard.short
            font.weight: Font.Medium
        }

        Column {
            visible: Theme.fluent
            anchors.verticalCenter: parent.verticalCenter

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Keyboard.language
                font.pixelSize: 11
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Keyboard.region
                font.pixelSize: 11
            }
        }
    }

    Slot {
        visible: Audio.sharing || Audio.listening
        onClicked: Audio.toggleMic()

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Icon {
                visible: Audio.sharing
                name: "screen_share"
                fill: 1
                color: Theme.c.error
            }

            Icon {
                visible: Audio.listening
                name: Audio.micMuted ? "mic_off" : "mic"
                fill: 1
                color: Audio.micMuted ? Theme.c.onSurfaceVariant : Theme.c.error
            }
        }
    }

    Slot {
        visible: status.grouped
        open: ["dashboard", "audio", "wifi", "bluetooth", "battery"].includes(Panels.open)
        marked: false
        onClicked: open ? Panels.close() : Panels.toggle("dashboard")
        onRightClicked: at => Panels.settings(at < volume.x - 5 ? "network" : Power.present && at > volume.x + volume.width + 5 ? "power" : "sound")
        onMiddleClicked: Audio.toggleMute()
        onScrolled: delta => Audio.step(delta * 0.05)

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                size: 19
                name: Net.online ? Net.icon : "public"
            }

            Icon {
                id: volume

                anchors.verticalCenter: parent.verticalCenter
                size: 19
                name: Audio.icon
            }

            Item {
                id: battery

                visible: Power.present
                anchors.verticalCenter: parent.verticalCenter
                width: 23
                height: 12
                readonly property color ink: Settings.contrast ? Theme.c.onSurface : Power.charging ? "#16a34a" : Power.low ? Theme.c.error : Power.profile === "Saver" ? "#da9700" : Theme.c.onSurface

                Rectangle {
                    width: 20
                    height: 12
                    radius: 3
                    color: "transparent"
                    border.color: battery.ink

                    Rectangle {
                        x: 2
                        y: 2
                        width: Math.round(16 * Math.max(0, Math.min(1, Power.level)))
                        height: 8
                        radius: 1
                        color: battery.ink
                    }
                }

                Rectangle {
                    x: 21
                    y: 4
                    width: 2
                    height: 4
                    radius: 1
                    color: battery.ink
                }

                Icon {
                    visible: Power.charging
                    x: 3
                    anchors.verticalCenter: parent.verticalCenter
                    name: "bolt"
                    fill: 1
                    size: 14
                    color: Power.level > 0.6 ? "#ffffff" : Theme.c.onSurface
                }
            }
        }
    }

    Slot {
        visible: !status.grouped
        open: Panels.open === "wifi"
        onClicked: Panels.toggle("wifi")
        onRightClicked: Net.toggleWifi()

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Net.icon
            fill: Net.online ? 1 : 0
            color: Net.online ? Theme.c.onSurface : Theme.c.onSurfaceVariant
        }
    }

    Slot {
        visible: !status.grouped && Bluetooth.defaultAdapter !== null
        open: Panels.open === "bluetooth"
        onClicked: Panels.toggle("bluetooth")
        onRightClicked: if (Bluetooth.defaultAdapter)
            Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: !(Bluetooth.defaultAdapter?.enabled ?? false) ? "bluetooth_disabled" : Bluetooth.devices.values.some(d => d.connected) ? "bluetooth_connected" : "bluetooth"
            color: Bluetooth.defaultAdapter?.enabled ? Theme.c.onSurface : Theme.c.onSurfaceVariant
        }
    }

    Slot {
        visible: !status.grouped
        open: Panels.open === "audio"
        onClicked: Panels.toggle("audio")
        onMiddleClicked: Audio.toggleMute()
        onRightClicked: Audio.toggleMute()
        onScrolled: delta => Audio.step(delta * 0.05)

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: Audio.icon
                fill: 1
                color: Audio.muted ? Theme.c.onSurfaceVariant : Theme.c.onSurface
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Audio.muted ? "" : Math.round(Audio.volume * 100)
                visible: text !== ""
                font.pixelSize: Theme.font.small
                font.family: Theme.font.mono
            }
        }
    }

    Slot {
        visible: !status.grouped
        open: Panels.open === "battery"
        onClicked: Panels.toggle("battery")
        onRightClicked: Power.cycleProfile()

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: !Power.present ? (Power.profile === "Saver" ? "energy_savings_leaf" : Power.profile === "Performance" ? "bolt" : "balance") : Power.icon
                rotation: Power.present ? 90 : 0
                fill: 1
                color: Power.low ? Theme.c.error : Power.charging ? Theme.c.primary : Theme.c.onSurface
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                visible: Power.present
                text: Math.round(Power.level * 100) + "%"
                font.pixelSize: Theme.font.small
                font.family: Theme.font.mono
            }
        }
    }

    Slot {
        visible: !status.compact && !status.grouped
        open: Panels.open === "capture"
        onClicked: Panels.toggle("capture")
        onRightClicked: Shot.take("region")

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "screenshot_region"
        }
    }

    Slot {
        visible: !status.compact && !status.grouped
        open: Panels.open === "clipboard"
        onClicked: Panels.toggle("clipboard")

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "content_paste"
        }
    }

    Clock {
        visible: status.clock
        anchors.verticalCenter: parent.verticalCenter
    }

    Slot {
        visible: !status.compact && !status.grouped
        open: Panels.open === "session"
        onClicked: Panels.toggle("session")

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: "power_settings_new"
            color: Theme.c.error
        }
    }
}
