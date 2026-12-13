import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.theme
import qs.components
import qs.services

Island {
    id: root

    implicitHeight: content.implicitHeight + Theme.size.pad * 2
    color: Theme.c.surfaceContainer

    Column {
        id: content

        anchors.fill: parent
        anchors.margins: Theme.size.pad
        spacing: Theme.size.gap

        Grid {
            id: tiles

            readonly property real cell: (width - spacing * (columns - 1)) / columns

            width: parent.width
            columns: 4
            spacing: Theme.size.gap

            Tile {
                width: tiles.cell
                icon: Net.icon
                title: "Network"
                detail: Net.label
                active: Networking.wifiEnabled || Net.wired !== null
                more: "wifi"
                onClicked: Net.toggleWifi()
            }

            Tile {
                width: tiles.cell
                readonly property var adapter: Bluetooth.defaultAdapter
                readonly property var device: Bluetooth.devices.values.find(d => d.connected)

                icon: adapter?.enabled ? "bluetooth" : "bluetooth_disabled"
                title: "Bluetooth"
                detail: !adapter ? "Unavailable" : !adapter.enabled ? "Off" : device ? device.name : "On"
                active: adapter?.enabled ?? false
                more: "bluetooth"
                onClicked: if (adapter)
                    adapter.enabled = !adapter.enabled
            }

            Tile {
                width: tiles.cell
                icon: Settings.dnd ? "do_not_disturb_on" : "notifications"
                title: "Silence"
                detail: Settings.dnd ? "On" : "Off"
                active: Settings.dnd
                onClicked: Settings.dnd = !Settings.dnd
            }

            Tile {
                width: tiles.cell
                icon: Theme.mode === "dark" ? "dark_mode" : "light_mode"
                title: "Theme"
                detail: Theme.mode === "dark" ? "Dark" : "Light"
                active: Theme.mode === "dark"
                onClicked: Quickshell.execDetached(["igris", "mode"])
            }

            Tile {
                width: tiles.cell
                icon: "speed"
                title: "Power"
                detail: Power.profile
                active: Power.profile !== "Balanced"
                onClicked: Power.cycleProfile()
            }

            Tile {
                width: tiles.cell
                icon: Display.awake ? "coffee" : "bedtime"
                title: "Awake"
                detail: Display.awake ? "Never idle" : "Idle allowed"
                active: Display.awake
                onClicked: Display.awake = !Display.awake
            }

            Tile {
                width: tiles.cell
                icon: "nightlight"
                title: "Night light"
                detail: !Settings.night ? "Off" : Settings.nightScheduled ? "19:30 to 07:00" : Settings.nightTemperature + " K"
                active: Settings.night
                more: "preferences"
                onClicked: Settings.night = !Settings.night
            }

            Tile {
                width: tiles.cell
                icon: "keyboard"
                title: "Layout"
                detail: Keyboard.layout
                active: false
                onClicked: Keyboard.next()
                Component.onCompleted: Keyboard.refresh()
            }
        }

        Row {
            width: parent.width
            spacing: Theme.size.gap

            Slider {
                width: (parent.width - Theme.size.gap * (Brightness.available ? 6 : 5) - 32 * 5) / (Brightness.available ? 2 : 1)
                icon: Audio.icon
                value: Audio.muted ? 0 : Audio.volume
                onMoved: v => Audio.setVolume(v)
            }

            Slider {
                visible: Brightness.available
                width: (parent.width - Theme.size.gap * 6 - 32 * 5) / 2
                icon: "brightness_6"
                value: Brightness.value
                onMoved: v => Brightness.step(v - Brightness.value)
            }

            Button {
                icon: Audio.micMuted ? "mic_off" : "mic"
                active: !Audio.micMuted
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Audio.toggleMic()
            }

            Button {
                icon: "wallpaper"
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Panels.toggle("walls")
            }

            Button {
                icon: "content_paste"
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Panels.toggle("clipboard")
            }

            Button {
                icon: "screenshot_region"
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Panels.toggle("capture")
            }

            Button {
                icon: "settings"
                anchors.verticalCenter: parent.verticalCenter
                onClicked: Panels.toggle("preferences")
            }
        }
    }
}
