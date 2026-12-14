import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Widgets
import Quickshell.Io
import qs.theme
import qs.components
import qs.services
import "../../lib/winlayout.js" as Layout

Overlay {
    name: "dashboard"
    when: Theme.fluent

    content: FocusScope {
        id: quick

        property bool editing: false
        property int page: 0
        readonly property int pages: Math.max(1, Math.ceil(chosen.length / 6))
        onEditingChanged: page = 0
        onPagesChanged: page = Math.min(page, pages - 1)
        Keys.onPressed: event => {
            if (!editing && (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)) {
                page = Math.max(0, Math.min(pages - 1, page + (event.key === Qt.Key_PageDown ? 1 : -1)));
                event.accepted = true;
            }
        }
        property bool airplane: false

        readonly property var all: ["wifi", "bluetooth", "mic", "energy", "night", "dnd", "dark", "awake", "keyboard", "airplane", "vpn", "access"]
        property var vpn: null
        readonly property var chosen: Layout.quickTiles(Settings.quickTiles, all)
        readonly property var order: editing ? chosen.concat(all.filter(k => !chosen.includes(k))) : chosen
        property string lifted: ""
        property int over: -1

        function shows(key) {
            const i = chosen.indexOf(key);
            return editing || (i >= page * 6 && i < (page + 1) * 6);
        }

        function slot(key) {
            const shown = lifted !== "" && over >= 0 ? order.filter(k => k !== lifted) : order;
            if (lifted !== "" && over >= 0)
                shown.splice(over, 0, lifted);
            const i = Math.max(0, shown.indexOf(key));
            return Qt.point((i % 3) * 108, Math.floor((editing ? i : i % 6) / 3) * 82);
        }

        function drag(key, x, y) {
            lifted = key;
            over = Math.max(0, Math.min(chosen.length - 1, Math.floor(y / 82) * 3 + Math.floor(x / 108)));
        }

        function drop() {
            if (lifted !== "" && over >= 0) {
                const list = chosen.filter(k => k !== lifted);
                list.splice(over, 0, lifted);
                Settings.quickTiles = list;
            }
            lifted = "";
            over = -1;
        }

        function flip(key) {
            const list = Settings.quickTiles;
            Settings.quickTiles = list.includes(key) ? list.filter(k => k !== key) : list.concat([key]);
        }

        focus: true
        Keys.onEscapePressed: editing ? editing = false : Panels.close()
        Component.onCompleted: radios.running = true

        Process {
            id: tunnels

            running: true
            command: ["igris", "net"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const list = JSON.parse(text).connections.filter(c => c.type === "vpn");
                        quick.vpn = list.find(c => c.active) ?? list[0] ?? null;
                    } catch (e) {}
                }
            }
        }

        Process {
            id: tunnel

            onExited: tunnels.running = true
        }

        Process {
            id: radios

            command: ["igris", "airplane"]
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        quick.airplane = JSON.parse(text).on;
                    } catch (e) {}
                }
            }
        }

        Process {
            id: flipRadios

            command: ["igris", "airplane", "toggle"]
            onExited: radios.running = true
        }

        Column {
            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            spacing: Theme.size.gap
            width: 360

            Panel {
                id: media

                visible: Media.player !== null
                width: parent.width
                height: 116

                Row {
                    x: 16
                    y: 14
                    spacing: 8

                    Icon {
                        name: "music_note"
                        size: 14
                        color: Theme.c.onSurfaceVariant
                    }

                    Label {
                        text: Media.player?.identity ?? ""
                        font.pixelSize: Theme.font.small
                        color: Theme.c.onSurfaceVariant
                    }
                }

                Column {
                    x: 16
                    y: 36
                    width: parent.width - 32 - cover.width - 12

                    Label {
                        width: parent.width
                        text: Media.title
                        elide: Text.ElideRight
                        font.weight: Font.DemiBold
                    }

                    Label {
                        width: parent.width
                        text: Media.artist
                        elide: Text.ElideRight
                        font.pixelSize: Theme.font.small
                        color: Theme.c.onSurfaceVariant
                    }
                }

                ClippingRectangle {
                    id: cover

                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    y: 14
                    width: 52
                    height: 52
                    radius: Theme.size.control
                    color: Theme.alpha(Theme.c.onSurface, 0.06)

                    Image {
                        anchors.fill: parent
                        source: Media.art
                        sourceSize: Qt.size(104, 104)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 8
                    spacing: 8

                    Button {
                        icon: "skip_previous"
                        onClicked: Media.player.previous()
                    }

                    Button {
                        icon: Media.live ? "pause" : "play_arrow"
                        onClicked: Media.player.togglePlaying()
                    }

                    Button {
                        icon: "skip_next"
                        onClicked: Media.player.next()
                    }
                }
            }

            Panel {
                width: parent.width
                height: body.implicitHeight + foot.height
                Component.onCompleted: Keyboard.refresh()

                Column {
                    id: body

                    width: parent.width
                    topPadding: 20
                    bottomPadding: 16
                    spacing: 14

                    Item {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 3 * 108 - 12
                        height: quick.editing ? Math.ceil(quick.order.length / 3) * 82 - 4 : quick.chosen.length > 3 ? 160 : 78

                        WheelHandler {
                            enabled: !quick.editing && quick.pages > 1
                            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                            onWheel: event => quick.page = Math.max(0, Math.min(quick.pages - 1, quick.page - Math.sign(event.angleDelta.y)))
                        }

                        Label {
                            visible: !quick.editing && !quick.chosen.length
                            anchors.centerIn: parent
                            text: "Select Edit to add quick settings"
                        }

                        Column {
                            visible: !quick.editing && quick.pages > 1
                            x: parent.width + 2
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 7

                            Button {
                                width: 20
                                height: 28
                                icon: "keyboard_arrow_up"
                                iconSize: 14
                                enabled: quick.page > 0
                                opacity: enabled ? 1 : 0.35
                                onClicked: quick.page--
                            }

                            Repeater {
                                model: quick.pages

                                Rectangle {
                                    required property int index

                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 4
                                    height: index === quick.page ? 12 : 4
                                    radius: 2
                                    color: index === quick.page ? Theme.c.primary : Theme.c.outline
                                }
                            }

                            Button {
                                width: 20
                                height: 28
                                icon: "keyboard_arrow_down"
                                iconSize: 14
                                enabled: quick.page + 1 < quick.pages
                                opacity: enabled ? 1 : 0.35
                                onClicked: quick.page++
                            }
                        }

                        component Action: Toggle {
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: quick.chosen.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
                            z: lifted ? 2 : 0
                            onDragged: (px, py) => {
                                x = px - width / 2;
                                y = py - 24;
                                quick.drag(key, px, py);
                            }
                            onDropped: {
                                quick.drop();
                                x = Qt.binding(() => quick.slot(key).x);
                                y = Qt.binding(() => quick.slot(key).y);
                            }
                        }

                        Action {
                            key: "wifi"
                            readonly property bool on: Networking.wifiEnabled && Net.wifi !== null

                            icon: on ? "wifi" : "wifi_off"
                            title: Net.active?.name || "Wi-Fi"
                            active: on
                            more: "wifi"
                            onClicked: Net.wifi ? Net.toggleWifi() : Panels.toggle("wifi")
                        }

                        Action {
                            key: "bluetooth"
                            readonly property var adapter: Bluetooth.defaultAdapter
                            readonly property var device: Bluetooth.devices.values.find(d => d.connected)

                            icon: adapter?.enabled ? "bluetooth" : "bluetooth_disabled"
                            title: device ? device.name : "Bluetooth"
                            active: adapter?.enabled ?? false
                            more: "bluetooth"
                            onClicked: {
                                if (adapter)
                                    adapter.enabled = !adapter.enabled;
                                else
                                    Panels.toggle("bluetooth");
                            }
                        }

                        Action {
                            key: "mic"
                            icon: Audio.micMuted ? "mic_off" : "mic"
                            title: "Microphone"
                            active: !Audio.micMuted
                            onClicked: Audio.source?.ready ? Audio.toggleMic() : Panels.settings("sound")
                        }

                        Action {
                            key: "energy"
                            icon: "eco"
                            title: Power.present ? "Energy saver" : "Power mode"
                            active: Power.profile === "Saver"
                            onClicked: Power.cycleProfile()
                        }

                        Action {
                            key: "night"
                            icon: "nightlight"
                            title: "Night light"
                            active: Settings.night
                            onClicked: Settings.night = !Settings.night
                        }

                        Action {
                            key: "dnd"
                            icon: Settings.dnd ? "notifications_off" : "notifications"
                            title: "Do not disturb"
                            active: Settings.dnd
                            onClicked: Settings.dnd = !Settings.dnd
                        }

                        Action {
                            key: "dark"
                            icon: "dark_mode"
                            title: "Dark mode"
                            active: Theme.mode === "dark"
                            onClicked: Quickshell.execDetached(["igris", "mode"])
                        }

                        Action {
                            key: "awake"
                            icon: "coffee"
                            title: "Stay awake"
                            active: Display.awake
                            onClicked: Display.awake = !Display.awake
                        }

                        Action {
                            key: "keyboard"
                            icon: "keyboard"
                            title: Keyboard.layout && Keyboard.layout !== "Unknown" ? Keyboard.layout : "Keyboard"
                            onClicked: Keyboard.names.length > 1 ? Panels.toggle("layouts") : Panels.settings("time")
                        }

                        Action {
                            key: "airplane"
                            icon: "flight"
                            title: "Airplane mode"
                            active: quick.airplane
                            onClicked: flipRadios.running = true
                        }

                        Action {
                            key: "vpn"
                            icon: "vpn_key"
                            title: quick.vpn ? quick.vpn.name : "VPN"
                            active: quick.vpn?.active ?? false
                            onClicked: {
                                if (!quick.vpn) {
                                    Panels.settings("network/VPN");
                                    return;
                                }
                                tunnel.command = ["igris", "net", quick.vpn.active ? "down" : "up", quick.vpn.uuid];
                                tunnel.running = true;
                            }
                        }

                        Action {
                            key: "access"
                            icon: "accessibility"
                            title: "Accessibility"
                            onClicked: Panels.settings("access")
                        }
                    }

                    Slider {
                        visible: Brightness.available
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width - 40
                        icon: "brightness_6"
                        value: Brightness.value
                        onMoved: v => Brightness.set(v)
                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width - 40

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            icon: Audio.icon
                            onClicked: Audio.ready ? Audio.toggleMute() : Panels.toggle("audio")
                        }

                        Slider {
                            visible: Audio.ready
                            width: parent.width - 64
                            value: Audio.muted ? 0 : Audio.volume
                            onMoved: v => Audio.setVolume(v)
                        }

                        Label {
                            visible: !Audio.ready
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 64
                            leftPadding: 8
                            text: "No audio output"
                            color: Theme.c.onSurfaceVariant
                        }

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            icon: "chevron_right"
                            implicitWidth: 32
                            onClicked: Panels.toggle("audio")
                        }
                    }
                }

                Rectangle {
                    id: foot

                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 48
                    bottomLeftRadius: Theme.size.overlay
                    bottomRightRadius: Theme.size.overlay
                    color: Theme.alpha(Theme.c.onSurface, 0.035)

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Theme.stroke
                    }

                    Button {
                        visible: Power.present
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        icon: Power.icon
                        text: Math.round(Power.level * 100) + "%"
                        onClicked: Panels.toggle("battery")
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        Button {
                            visible: quick.editing
                            text: "Done"
                            active: true
                            onClicked: quick.editing = false
                        }

                        Button {
                            visible: !quick.editing
                            icon: "edit"
                            onClicked: quick.editing = true
                        }

                        Button {
                            icon: "settings"
                            onClicked: Panels.settings("home")
                        }
                    }
                }
            }
        }
    }
}
