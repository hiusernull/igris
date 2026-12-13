import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property bool dock: Theme.layout === "dock"
    readonly property int size: dock ? Theme.size.bar + 4 : Theme.size.bar + Theme.size.gap

    function toggle(name) {
        Panels.toggle(name);
    }

    function toggleAt(name, item) {
        Panels.at = item.mapToItem(null, 0, 0).x;
        Panels.toggle(name);
    }

    screen: modelData
    anchors {
        top: !Theme.bottom
        bottom: Theme.bottom
        left: true
        right: true
    }
    implicitHeight: size
    exclusiveZone: size
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.c.surfaceContainer, 0.96)

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: Theme.bottom ? parent.top : undefined
            anchors.bottom: Theme.bottom ? undefined : parent.bottom
            height: 1
            color: Theme.alpha(Theme.c.outlineVariant, 0.7)
        }
    }

    Row {
        id: left

        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        visible: root.width > 1000 && !root.dock
        Component.onCompleted: {
            Stats.users++;
            Weather.refresh();
        }
        Component.onDestruction: Stats.users--

        Slot {
            id: weatherSlot

            boxed: true
            visible: Settings.weather && Weather.ready
            open: Panels.open === "weather"
            onClicked: root.toggleAt("weather", weatherSlot)

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.icon
                    size: 26
                    fill: 1
                    color: Theme.c.tertiary
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        text: Weather.temperature + "°C"
                        font.weight: Font.DemiBold
                    }

                    Label {
                        text: Weather.condition
                        font.pixelSize: Theme.font.small
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }
        }

        Repeater {
            model: [
                {
                    kind: "cpu",
                    icon: "speed",
                    name: "CPU"
                },
                {
                    kind: "memory",
                    icon: "memory_alt",
                    name: "RAM"
                },
                {
                    kind: "temp",
                    icon: "thermostat",
                    name: "TEMP"
                }
            ]

            Slot {
                id: meterSlot

                required property var modelData

                boxed: true
                visible: modelData.kind !== "temp" || Stats.temperature > 0
                open: Panels.open === modelData.kind
                onClicked: root.toggleAt(modelData.kind, meterSlot)

                Meter {
                    icon: meterSlot.modelData.icon
                    name: meterSlot.modelData.name
                    value: meterSlot.modelData.kind === "cpu" ? Stats.cpu : meterSlot.modelData.kind === "memory" ? Stats.memory : Stats.temperature / 100
                    reading: meterSlot.modelData.kind === "temp" ? Math.round(Stats.temperature) + "°" : Math.round(value * 100) + "%"
                }
            }
        }
    }

    Row {
        anchors.centerIn: root.dock ? undefined : parent
        anchors.left: root.dock ? parent.left : undefined
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Slot {
            open: Panels.open === "launcher"
            onClicked: root.toggle("launcher")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: "cloud"
                size: 26
                fill: 1
                color: Theme.c.primary
            }
        }

        Slot {
            visible: !root.dock
            onClicked: Panels.search("")
            pad: 12

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    size: 20
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.width > 1300
                    text: "Search"
                    color: Theme.c.onSurfaceVariant
                    rightPadding: 40
                }
            }
        }

        Slot {
            pad: 8

            Workspaces {
                anchors.verticalCenter: parent.verticalCenter
                screen: root.modelData
            }
        }

        Tasks {
            visible: !root.dock
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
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
                    text: "stop_circle"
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
            onRightClicked: root.toggle("dashboard")
            onScrolled: delta => delta > 0 ? Media.player.previous() : Media.player.next()

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: "music_note"
                color: Theme.c.primary
            }
        }

        Tray {
            anchors.verticalCenter: parent.verticalCenter
            window: root
        }

        Slot {
            open: Panels.open === "layouts"
            onClicked: root.toggle("layouts")
            onRightClicked: Keyboard.next()

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Keyboard.short
                font.weight: Font.Medium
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
                    text: "screen_share"
                    fill: 1
                    color: Theme.c.error
                }

                Icon {
                    visible: Audio.listening
                    text: Audio.micMuted ? "mic_off" : "mic"
                    fill: 1
                    color: Audio.micMuted ? Theme.c.onSurfaceVariant : Theme.c.error
                }
            }
        }

        Slot {
            open: Panels.open === "wifi"
            onClicked: root.toggle("wifi")
            onRightClicked: Net.toggleWifi()

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: Net.icon
                fill: Net.online ? 1 : 0
                color: Net.online ? Theme.c.onSurface : Theme.c.onSurfaceVariant
            }
        }

        Slot {
            visible: Bluetooth.defaultAdapter !== null
            open: Panels.open === "bluetooth"
            onClicked: root.toggle("bluetooth")
            onRightClicked: if (Bluetooth.defaultAdapter)
                Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: !(Bluetooth.defaultAdapter?.enabled ?? false) ? "bluetooth_disabled" : Bluetooth.devices.values.some(d => d.connected) ? "bluetooth_connected" : "bluetooth"
                color: Bluetooth.defaultAdapter?.enabled ? Theme.c.onSurface : Theme.c.onSurfaceVariant
            }
        }

        Slot {
            open: Panels.open === "audio"
            onClicked: root.toggle("audio")
            onMiddleClicked: Audio.toggleMute()
            onRightClicked: Audio.toggleMute()
            onScrolled: delta => Audio.step(delta * 0.05)

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Audio.icon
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
            open: Panels.open === "battery"
            onClicked: root.toggle("battery")
            onRightClicked: Power.cycleProfile()

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: !Power.present ? (Power.profile === "Saver" ? "energy_savings_leaf" : Power.profile === "Performance" ? "bolt" : "balance") : Power.icon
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
            open: Panels.open === "capture"
            onClicked: root.toggle("capture")
            onRightClicked: Shot.take("region")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: "screenshot_region"
            }
        }

        Slot {
            open: Panels.open === "clipboard"
            onClicked: root.toggle("clipboard")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: "content_paste"
            }
        }

        Clock {
            anchors.verticalCenter: parent.verticalCenter
        }

        Slot {
            open: Panels.open === "session"
            onClicked: root.toggle("session")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: "power_settings_new"
                color: Theme.c.error
            }
        }
    }
}
