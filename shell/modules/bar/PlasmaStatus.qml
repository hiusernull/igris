import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Services.SystemTray
import qs.components
import qs.services
import qs.theme

Row {
    id: status

    required property var bar
    readonly property bool small: bar.width < 600
    readonly property bool tiny: bar.width < 430
    readonly property int trayLimit: small ? 0 : bar.compact ? 2 : bar.width < 1000 ? 4 : 6
    spacing: bar.compact ? 0 : 1
    height: bar.controlHeight

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PlasmaButton {
        bar: status.bar
        visible: Record.active
        title: "Stop Recording · " + Record.elapsed
        glyph: "stop_circle"
        ink: Theme.c.error
        onActivated: Record.stop()
    }

    PlasmaButton {
        bar: status.bar
        visible: Audio.listening || Audio.sharing
        title: Audio.sharing ? "Screen sharing is active" : Audio.micMuted ? "Unmute Microphone" : "Mute Microphone"
        glyph: Audio.sharing ? "screen_share" : Audio.micMuted ? "mic_off" : "mic"
        ink: Theme.c.error
        onActivated: Audio.sharing ? Panels.settings("privacy") : Audio.toggleMic()
    }

    Repeater {
        model: SystemTray.items.values.slice(0, status.trayLimit)
        TrayTile {
            host: status.bar
            anchors.verticalCenter: parent.verticalCenter
            width: 25
            height: 29
        }
    }

    PlasmaButton {
        bar: status.bar
        visible: SystemTray.items.values.length > status.trayLimit && !status.tiny
        title: "More Status Icons"
        popup: "tray"
        glyph: "more_horiz"
    }

    PlasmaButton {
        bar: status.bar
        visible: !bar.compact && Media.player !== null
        title: (Media.live ? "Pause " : "Play ") + Media.title
        glyph: Media.live ? "pause" : "play_arrow"
        onActivated: Media.player?.togglePlaying()
        alternate: () => Panels.toggle("dashboard")
        wheelAction: direction => direction > 0 ? Media.player?.previous() : Media.player?.next()
    }

    PlasmaButton {
        bar: status.bar
        visible: !bar.compact
        title: "Clipboard"
        popup: "clipboard"
        glyph: "content_paste"
    }

    PlasmaButton {
        bar: status.bar
        visible: !status.small && Keyboard.known && Keyboard.names.length > 1
        title: Keyboard.layout
        popup: "layouts"
        alternate: () => Keyboard.next()
        Label {
            anchors.centerIn: parent
            text: Keyboard.short
            font.pixelSize: 12
        }
    }

    PlasmaButton {
        bar: status.bar
        visible: !status.small && !!Bluetooth.defaultAdapter
        title: "Bluetooth"
        popup: "bluetooth"
        glyph: Bluetooth.defaultAdapter?.enabled ? "bluetooth" : "bluetooth_disabled"
        alternate: () => Panels.settings("bluetooth")
    }

    PlasmaButton {
        bar: status.bar
        visible: !status.tiny
        popup: "wifi"
        title: Net.label
        glyph: Net.icon
        alternate: () => Panels.settings("network")
    }

    PlasmaButton {
        bar: status.bar
        popup: "audio"
        title: !Audio.ready ? "Audio Volume" : Audio.muted ? "Muted" : "Volume · " + Math.round(Audio.volume * 100) + "%"
        glyph: Audio.icon
        alternate: () => Panels.settings("sound")
        middle: () => Audio.toggleMute()
        wheelAction: direction => Audio.step(direction * 0.05)
    }

    PlasmaButton {
        bar: status.bar
        visible: Power.present && !status.tiny
        popup: "battery"
        title: "Battery · " + Math.round(Power.level * 100) + "%"
        glyph: Power.icon
        ink: Power.low ? Theme.c.error : Theme.c.onSurface
        alternate: () => Panels.settings("power")
    }

    PlasmaButton {
        bar: status.bar
        visible: !status.small
        title: "Notifications" + (Notifs.unread ? " · " + Notifs.unread + " unread" : "")
        glyph: Settings.dnd ? "notifications_off" : Notifs.unread ? "notifications_unread" : "notifications"
        popup: "center"
        middle: () => Settings.dnd = !Settings.dnd
        alternate: () => Panels.settings("notifications")
    }

    PlasmaButton {
        bar: status.bar
        title: "Status and Notifications"
        popup: "dashboard"
        glyph: Theme.bottom ? "keyboard_arrow_up" : "keyboard_arrow_down"
        width: 25
    }

    PlasmaButton {
        bar: status.bar
        title: Qt.formatDate(clock.date, "dddd, d MMMM yyyy")
        popup: "center"
        width: Math.min(status.small ? 86 : 124, Math.max(Settings.clock24 ? 62 : 82, dateLine.visible ? Math.ceil(dateMetrics.advanceWidth) + 12 : 0))
        TextMetrics {
            id: dateMetrics
            font.family: Theme.font.sans
            font.pixelSize: 11
            text: Qt.formatDate(clock.date, Settings.dateFormat)
        }
        alternate: () => Panels.settings("time")

        Column {
            anchors.centerIn: parent
            width: parent.width - 6
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
            Label {
                id: dateLine
                visible: Settings.showDate && !status.tiny
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: dateMetrics.text
                font.pixelSize: 11
            }
        }
    }

    PlasmaButton {
        id: peek
        bar: status.bar
        width: 22
        title: "Show Desktop"
        onActivated: bar.desktop("show")
        alternate: () => Panels.toggle("taskview")

        Rectangle {
            anchors.centerIn: parent
            width: 13
            height: 17
            radius: 2
            color: "transparent"
            border.color: Theme.c.onSurface
            Rectangle {
                x: 3
                y: 3
                width: parent.width - 6
                height: 2
                color: Theme.c.onSurface
            }
        }
    }
}
