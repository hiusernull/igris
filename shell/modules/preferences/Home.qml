import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.Pipewire
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property string page: "home"

    signal go(string key)

    spacing: Theme.fluent ? 3 : 6

    FileView {
        id: host

        path: "/etc/hostname"
        printErrors: false
    }

    Column {
        width: parent.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.page === "home"

        Rectangle {
            width: parent.width
            height: 132
            radius: Theme.size.radius
            color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
            border.width: 1
            border.color: Theme.stroke

            Rectangle {
                id: shot

                x: 16
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.legacy ? 112 : 168
                height: 100
                radius: Theme.size.control
                color: Theme.c.surfaceContainerHigh
                clip: true

                Image {
                    anchors.fill: parent
                    source: Theme.wallpaper ? "file://" + Theme.wallpaper : ""
                    sourceSize: Qt.size(336, 200)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            Column {
                anchors.left: shot.right
                anchors.leftMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Label {
                    text: host.text().trim() || "This device"
                    font.pixelSize: Theme.font.title + 4
                    font.weight: Font.DemiBold
                }

                Label {
                    text: "igris · " + (Theme.style === "xp" ? "Windows XP" : Theme.style.charAt(0).toUpperCase() + Theme.style.slice(1)) + " design"
                    color: Theme.c.onSurfaceVariant
                }

                Button {
                    text: "Change wallpaper"
                    onClicked: Panels.toggle("walls")
                }
            }

            Row {
                visible: parent.width >= 570
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 18

                Repeater {
                    model: [[Net.icon, Net.label, "network"], [Bluetooth.defaultAdapter?.enabled ? "bluetooth" : "bluetooth_disabled", "Bluetooth", "bluetooth"]]

                    Column {
                        required property var modelData

                        spacing: 4

                        Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            name: modelData[0]
                            size: 24
                            color: Theme.c.primary
                        }

                        Label {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: Math.min(implicitWidth, 110)
                            text: modelData[1]
                            elide: Text.ElideRight
                            font.pixelSize: Theme.font.small
                        }

                        MouseArea {
                            width: 110
                            height: 48
                            y: -30
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.go(modelData[2])
                        }
                    }
                }
            }
        }

        Label {
            text: "Recommended settings"
            font.weight: Font.DemiBold
            topPadding: 10
        }

        Repeater {
            model: [
                {
                    icon: "dark_mode",
                    title: "Dark mode",
                    detail: "Apps and panels use dark colors",
                    on: Theme.mode === "dark",
                    flip: () => Quickshell.execDetached(["igris", "mode"])
                },
                {
                    icon: "nightlight",
                    title: "Night light",
                    detail: "Warmer colors to help you sleep",
                    on: Settings.night,
                    flip: () => Settings.night = !Settings.night
                },
                {
                    icon: "notifications_paused",
                    title: "Do not disturb",
                    detail: "Notifications go straight to the notification center",
                    on: Settings.dnd,
                    flip: () => Settings.dnd = !Settings.dnd
                },
                {
                    icon: "blur_on",
                    title: "Transparency effects",
                    detail: "Panels and flyouts let the wallpaper through",
                    on: Settings.transparency,
                    flip: () => Settings.transparency = !Settings.transparency
                }
            ]

            Entry {
                required property var modelData

                width: parent.width
                card: true
                icon: modelData.icon
                title: modelData.title
                detail: modelData.detail
                interactive: false

                Switch {
                    checked: modelData.on
                    onToggled: modelData.flip()
                }
            }
        }

        Label {
            text: "Find more"
            font.weight: Font.DemiBold
            topPadding: 10
        }

        Repeater {
            model: [["palette", "Personalization", "Colors, wallpaper, transparency", "personalization"], ["desktop_windows", "Display", "Brightness, scale and night light", "display"], ["battery_full", "Power & lock", "Sleep, screen off and lock", "power"], ["info", "About", "Device specifications", "about"]]

            Entry {
                required property var modelData

                width: parent.width
                card: true
                icon: modelData[0]
                title: modelData[1]
                detail: modelData[2]
                onClicked: root.go(modelData[3])

                Icon {
                    name: "chevron_right"
                    size: 18
                    color: Theme.c.onSurfaceVariant
                }
            }
        }
    }

    Column {
        width: parent.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.page === "bluetooth"

        Entry {
            width: parent.width
            card: true
            icon: "bluetooth"
            title: "Bluetooth"
            detail: Theme.mac && !Bluetooth.defaultAdapter ? "No Bluetooth adapter" : Bluetooth.defaultAdapter?.enabled ? "Discoverable as " + (Bluetooth.defaultAdapter?.name ?? "this device") : "Off"
            interactive: false

            Switch {
                visible: !Theme.mac || !!Bluetooth.defaultAdapter
                checked: Bluetooth.defaultAdapter?.enabled ?? false
                onToggled: value => {
                    if (Bluetooth.defaultAdapter)
                        Bluetooth.defaultAdapter.enabled = value;
                }
            }
        }

        Repeater {
            model: Bluetooth.devices.values.filter(d => d.paired || d.connected)

            Entry {
                required property var modelData

                width: parent.width
                card: true
                icon: modelData.icon?.includes("audio") || modelData.icon?.includes("headset") ? "headphones" : modelData.icon?.includes("input") ? "mouse" : "devices"
                title: modelData.name
                detail: modelData.connected ? "Connected" + (modelData.batteryAvailable ? " · " + Math.round(modelData.battery * 100) + "%" : "") : "Paired"
                interactive: false

                Button {
                    text: modelData.connected ? "Disconnect" : "Connect"
                    onClicked: modelData.connected = !modelData.connected
                }
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: "add"
            visible: !Theme.mac || !!Bluetooth.defaultAdapter
            title: "Add device"
            detail: "Pair headphones, keyboards, mice and more"
            onClicked: Panels.toggle("bluetooth")

            Icon {
                name: "chevron_right"
                size: 18
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    Column {
        id: sound

        width: parent.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.page === "sound"

        readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
        readonly property var sources: Pipewire.nodes.values.filter(n => !n.isSink && !n.isStream && n.audio && !(n.name ?? "").endsWith(".monitor"))

        Label {
            text: "Output"
            font.weight: Font.DemiBold
        }

        Entry {
            width: parent.width
            card: true
            icon: "speaker"
            title: "Choose where to play sound"
            interactive: false

            Choice {
                options: sound.sinks.map(n => n.description || n.nickname || n.name)
                current: sound.sinks.indexOf(Audio.sink)
                placeholder: "No output devices"
                onPicked: index => Pipewire.preferredDefaultAudioSink = sound.sinks[index]
            }
        }

        Rectangle {
            width: parent.width
            height: 64
            radius: Theme.size.radius
            color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
            border.width: 1
            border.color: Theme.stroke

            Slider {
                anchors.fill: parent
                anchors.margins: 16
                anchors.rightMargin: 60
                icon: Audio.icon
                enabled: !Theme.mac || Audio.ready
                opacity: enabled ? 1 : 0.4
                value: Audio.muted ? 0 : Audio.volume
                onMoved: value => Audio.setVolume(value)
            }

            Label {
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                text: Theme.mac && !Audio.ready ? "—" : Math.round(Audio.volume * 100)
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: "volume_off"
            title: "Mute"
            detail: Audio.sink?.description ?? (Theme.mac ? "Output unavailable" : "")
            interactive: false

            Switch {
                enabled: !Theme.mac || Audio.ready
                opacity: enabled ? 1 : 0.4
                checked: Audio.muted
                onToggled: Audio.toggleMute()
            }
        }

        Label {
            text: "Input"
            font.weight: Font.DemiBold
            topPadding: 10
        }

        Entry {
            width: parent.width
            card: true
            icon: "mic"
            title: "Choose a device for speaking or recording"
            interactive: false

            Choice {
                options: sound.sources.map(n => n.description || n.nickname || n.name)
                current: sound.sources.indexOf(Audio.source)
                placeholder: "No input devices"
                onPicked: index => Pipewire.preferredDefaultAudioSource = sound.sources[index]
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: Audio.micMuted ? "mic_off" : "mic"
            title: "Microphone"
            detail: Audio.source?.description ?? (Theme.mac ? "Input unavailable" : "")
            interactive: false

            Switch {
                enabled: !Theme.mac || !!Audio.source?.ready
                opacity: enabled ? 1 : 0.4
                checked: !Audio.micMuted
                onToggled: Audio.toggleMic()
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: "tune"
            title: "Volume mixer"
            detail: "Outputs, inputs and app volumes"
            onClicked: Panels.toggle("audio")

            Icon {
                name: "chevron_right"
                size: 18
                color: Theme.c.onSurfaceVariant
            }
        }
    }
}
