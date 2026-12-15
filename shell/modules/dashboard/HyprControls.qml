import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Flickable {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var connected: Bluetooth.devices.values.find(device => device.connected)
    readonly property int gap: 9

    implicitHeight: content.implicitHeight
    contentHeight: content.implicitHeight
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Component.onCompleted: {
        Stats.users++;
        Stats.watchers++;
    }
    Component.onDestruction: {
        Stats.users--;
        Stats.watchers--;
    }

    Connections {
        target: root.Window.window
        function onActiveFocusItemChanged() {
            if (!root || !content)
                return;
            const item = root.Window.window?.activeFocusItem;
            for (let node = item; node; node = node.parent) {
                if (node !== content)
                    continue;
                const y = item.mapToItem(content, 0, 0).y;
                if (y < root.contentY)
                    root.contentY = Math.max(0, y - 4);
                else if (y + item.height > root.contentY + root.height)
                    root.contentY = Math.min(root.contentHeight - root.height, y + item.height + 4 - root.height);
                break;
            }
        }
    }

    component ShortcutTile: Button {
        id: tile

        required property string glyph
        required property string title
        required property string detail
        property string more: ""

        width: (grid.width - grid.spacing * (grid.columns - 1)) / grid.columns
        height: Math.max(60, Theme.font.body + Theme.font.small + 28)
        radius: 15
        color: active ? Qt.tint(Theme.c.surfaceContainer, Theme.alpha(Theme.c.primary, hovered ? 0.26 : 0.17)) : hovered ? Theme.c.surfaceContainerHigh : Theme.c.surfaceContainer
        outlined: Settings.contrast !== ""
        Accessible.role: Accessible.Button
        Accessible.name: title + ", " + detail
        Accessible.onPressAction: clicked()
        onRightClicked: if (more) Panels.toggle(more)

        Rectangle {
            x: 9
            anchors.verticalCenter: parent.verticalCenter
            width: 34
            height: 34
            radius: 12
            color: tile.active ? Theme.c.primary : Theme.c.surfaceContainerHighest

            Icon {
                anchors.centerIn: parent
                name: tile.glyph
                fill: tile.active ? 1 : 0
                color: tile.active ? Theme.c.onPrimary : Theme.c.onSurfaceVariant
                size: 19
            }
        }

        Column {
            x: 52
            width: parent.width - x - (tile.more ? 32 : 8)
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Label {
                width: parent.width
                text: tile.title
                font.weight: Font.DemiBold
            }
            Label {
                width: parent.width
                text: tile.detail
                textFormat: Text.PlainText
                font.pixelSize: Theme.font.small
                color: tile.active ? Theme.c.primary : Theme.c.onSurfaceVariant
            }
        }

        Button {
            visible: tile.more !== ""
            anchors.right: parent.right
            anchors.rightMargin: 3
            anchors.verticalCenter: parent.verticalCenter
            width: 28
            height: parent.height - 10
            radius: 12
            icon: "chevron_right"
            Accessible.name: tile.title + " details"
            onClicked: Panels.toggle(tile.more)
        }
    }

    component Level: Row {
        id: level

        required property string title
        required property string glyph
        required property real value
        required property bool available
        required property bool muted
        signal adjust(real amount)
        signal press()

        width: parent.width
        height: 36
        spacing: 4

        Button {
            icon: level.glyph
            enabled: level.available
            active: level.muted && enabled
            opacity: enabled ? 1 : 0.5
            radius: 11
            implicitHeight: 36
            implicitWidth: 36
            Accessible.name: level.title
            onClicked: level.press()
            onScrolled: delta => level.adjust(Math.max(0, Math.min(1, level.value + delta * 0.05)))
        }
        Slider {
            visible: level.available
            width: parent.width - 94
            value: level.muted ? 0 : level.value
            activeFocusOnTab: true
            Accessible.name: level.title
            onMoved: v => level.adjust(v)
            Rectangle {
                anchors.fill: parent
                radius: 18
                color: "transparent"
                border.width: parent.activeFocus ? 2 : 0
                border.color: Theme.c.onSurface
            }
        }
        Label {
            visible: level.available
            width: 50
            height: parent.height
            text: level.muted ? "Muted" : Math.round(100 * level.value) + "%"
            horizontalAlignment: Text.AlignRight
            font.family: Theme.font.mono
            font.pixelSize: Theme.font.small + 1
        }
        Label {
            visible: !level.available
            width: parent.width - 42
            height: parent.height
            text: "No audio output"
            color: Theme.c.onSurfaceVariant
        }
    }

    Column {
        id: content

        width: root.width
        spacing: root.gap

        Grid {
            id: grid

            width: parent.width
            columns: width < 320 ? 1 : 2
            spacing: root.gap

            ShortcutTile {
                glyph: Net.icon
                title: Net.wired ? "Wired" : "Wi-Fi"
                detail: Net.online || Net.wifi ? Net.label : "Unavailable"
                active: Net.online || (!!Net.wifi && Networking.wifiEnabled)
                more: "wifi"
                onClicked: Net.wifi && !Net.wired ? Net.toggleWifi() : Panels.settings("network")
            }
            ShortcutTile {
                glyph: active ? "bluetooth" : "bluetooth_disabled"
                title: "Bluetooth"
                detail: !root.adapter ? "Unavailable" : active ? root.connected?.name || "On" : "Off"
                active: root.adapter?.enabled ?? false
                more: "bluetooth"
                onClicked: {
                    if (root.adapter)
                        root.adapter.enabled = !root.adapter.enabled;
                    else
                        Panels.settings("bluetooth");
                }
            }
            ShortcutTile {
                glyph: active ? "notifications_off" : "notifications"
                title: "Do not disturb"
                detail: active ? "On" : "Off"
                active: Settings.dnd
                onClicked: Settings.dnd = !Settings.dnd
            }
            ShortcutTile {
                glyph: active ? "coffee" : "bedtime"
                title: "Keep awake"
                detail: active ? "On" : "Off"
                active: Display.awake
                onClicked: Display.awake = !Display.awake
            }
            ShortcutTile {
                glyph: active ? "dark_mode" : "light_mode"
                title: "Appearance"
                detail: active ? "Dark" : "Light"
                active: Theme.mode === "dark"
                onClicked: Quickshell.execDetached(["igris", "mode"])
            }
            ShortcutTile {
                glyph: "nightlight"
                title: "Night light"
                detail: !active ? "Off" : Settings.nightScheduled ? "Scheduled" : Settings.nightTemperature + " K"
                active: Settings.night
                onClicked: Settings.night = !Settings.night
            }
        }

        Rectangle {
            width: parent.width
            height: levels.implicitHeight + 20
            radius: 15
            color: Theme.c.surfaceContainer

            Column {
                id: levels

                x: 10
                y: 10
                width: parent.width - 20
                spacing: 8

                Row {
                    width: parent.width
                    spacing: 4
                    Level {
                        width: parent.width - 76
                        title: "Volume"
                        glyph: Audio.icon
                        value: Audio.volume
                        muted: Audio.muted
                        available: Audio.ready
                        onPress: Audio.toggleMute()
                        onAdjust: amount => Audio.setVolume(amount)
                    }
                    Button {
                        enabled: Audio.source?.ready ?? false
                        opacity: enabled ? 1 : 0.4
                        active: enabled && Audio.micMuted
                        height: 36
                        radius: 11
                        icon: Audio.micMuted ? "mic_off" : "mic"
                        Accessible.name: Audio.micMuted ? "Unmute microphone" : "Mute microphone"
                        onClicked: Audio.toggleMic()
                    }
                    Button {
                        icon: "tune"
                        height: 36
                        Accessible.name: "Audio mixer"
                        onClicked: Panels.toggle("audio")
                    }
                }

                Level {
                    title: "Brightness"
                    glyph: "brightness_6"
                    visible: available
                    available: Brightness.available
                    value: Brightness.value
                    muted: false
                    onPress: Panels.settings("display")
                    onAdjust: amount => Brightness.set(amount)
                }
            }
        }

        Rectangle {
            visible: !!Media.player
            width: parent.width
            height: Math.max(80, Theme.font.body + Theme.font.small + 30)
            radius: 15
            color: Theme.c.surfaceContainer

            ClippingRectangle {
                id: cover

                x: 10
                y: 10
                width: parent.height - 20
                height: width
                radius: 11
                color: Theme.c.surfaceContainerHighest

                Image {
                    id: art

                    anchors.fill: parent
                    source: Media.art
                    sourceSize: Qt.size(128, 128)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                Icon {
                    visible: art.status !== Image.Ready
                    anchors.centerIn: parent
                    name: "music_note"
                    color: Theme.c.primary
                    size: 26
                }
            }
            Column {
                x: cover.width + 21
                width: parent.width - x - transport.width - 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Label {
                    width: parent.width
                    text: Media.title
                    textFormat: Text.PlainText
                    font.weight: Font.DemiBold
                }
                Label {
                    width: parent.width
                    text: Media.artist
                    textFormat: Text.PlainText
                    color: Theme.c.onSurfaceVariant
                    font.pixelSize: Theme.font.small
                }
            }
            Row {
                id: transport

                anchors.right: parent.right
                anchors.rightMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                Button {
                    icon: "skip_previous"
                    enabled: Media.player?.canGoPrevious ?? false
                    opacity: enabled ? 1 : 0.35
                    Accessible.name: "Previous track"
                    onClicked: Media.player?.previous()
                }
                Button {
                    enabled: Media.player?.canTogglePlaying ?? false
                    opacity: enabled ? 1 : 0.35
                    active: enabled
                    icon: Media.live ? "pause" : "play_arrow"
                    Accessible.name: Media.live ? "Pause" : "Play"
                    onClicked: Media.player?.togglePlaying()
                }
                Button {
                    icon: "skip_next"
                    enabled: Media.player?.canGoNext ?? false
                    opacity: enabled ? 1 : 0.35
                    Accessible.name: "Next track"
                    onClicked: Media.player?.next()
                }
            }
        }

        Button {
            width: parent.width
            radius: 15
            height: Math.max(74, Theme.font.body + Theme.font.small + 42)
            color: hovered ? Theme.c.surfaceContainerHigh : Theme.c.surfaceContainer
            Accessible.name: "System monitor"
            onClicked: Panels.toggle("taskmgr")

            Row {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 18

                Repeater {
                    id: meters
                    model: Stats.temperature > 0 ? ["CPU", "RAM", "TEMP"] : ["CPU", "RAM"]
                    Column {
                        required property string modelData
                        required property int index
                        readonly property real value: index === 0 ? Stats.cpu : index === 1 ? Stats.memory : Stats.temperature / 100
                        width: (parent.width - parent.spacing * (meters.count - 1)) / Math.max(1, meters.count)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4
                        Label {
                            text: parent.modelData
                            font.family: Theme.font.mono
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }
                        Label {
                            text: Math.round(100 * parent.value) + (parent.index === 2 ? "°C" : "%")
                            font.family: Theme.font.mono
                            font.weight: Font.DemiBold
                            font.pixelSize: Theme.font.title
                        }
                        Rectangle {
                            width: parent.width
                            height: 4
                            radius: 2
                            color: Theme.c.surfaceContainerHighest
                            Rectangle {
                                width: Math.max(0, Math.min(1, parent.parent.value)) * parent.width
                                height: 4
                                radius: 2
                                color: parent.parent.value > 0.85 ? Theme.c.error : Theme.c.primary
                            }
                        }
                    }
                }
            }
        }

        Button {
            width: parent.width
            height: 40
            radius: 13
            icon: Power.present ? Power.icon : "power"
            text: (Power.present ? Math.round(Power.level * 100) + "%  ·  " : "AC power  ·  ") + Power.profile
            color: hovered ? Theme.c.surfaceContainerHigh : Theme.c.surfaceContainer
            onClicked: Panels.settings("power")
        }
    }
}
