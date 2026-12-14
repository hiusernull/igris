import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Widgets
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "dashboard"
    when: Theme.fluent

    content: FocusScope {
        id: quick

        property bool editing: false
        property bool airplane: false

        readonly property var all: ["wifi", "bluetooth", "mic", "energy", "night", "dnd", "dark", "awake", "keyboard", "airplane", "vpn", "access"]
        property var vpn: null
        readonly property var chosen: Settings.quickTiles.filter(k => all.includes(k))
        readonly property var order: editing ? chosen.concat(all.filter(k => !chosen.includes(k))) : chosen
        property string lifted: ""
        property int over: -1

        function shows(key) {
            return editing || Settings.quickTiles.includes(key);
        }

        function slot(key) {
            const shown = lifted !== "" && over >= 0 ? order.filter(k => k !== lifted) : order;
            if (lifted !== "" && over >= 0)
                shown.splice(over, 0, lifted);
            const i = Math.max(0, shown.indexOf(key));
            return Qt.point((i % 3) * 108, Math.floor(i / 3) * 80);
        }

        function drag(key, x, y) {
            lifted = key;
            over = Math.max(0, Math.min(chosen.length - 1, Math.floor(y / 80) * 3 + Math.floor(x / 108)));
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
                        height: Math.ceil(quick.order.length / 3) * 80 - 4

                        Toggle {
                            key: "wifi"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            readonly property bool on: Networking.wifiEnabled || Net.wired !== null

                            icon: Net.icon
                            title: Net.wired ? "Ethernet" : Networking.wifiEnabled ? Net.label : "Wi-Fi"
                            active: on
                            more: "wifi"
                            onClicked: Net.toggleWifi()
                        }

                        Toggle {
                            key: "bluetooth"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            readonly property var adapter: Bluetooth.defaultAdapter
                            readonly property var device: Bluetooth.devices.values.find(d => d.connected)

                            icon: adapter?.enabled ? "bluetooth" : "bluetooth_disabled"
                            title: device ? device.name : "Bluetooth"
                            active: adapter?.enabled ?? false
                            more: "bluetooth"
                            onClicked: if (adapter)
                                adapter.enabled = !adapter.enabled
                        }

                        Toggle {
                            key: "mic"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: Audio.micMuted ? "mic_off" : "mic"
                            title: "Microphone"
                            active: !Audio.micMuted
                            onClicked: Audio.toggleMic()
                        }

                        Toggle {
                            key: "energy"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: "eco"
                            title: Power.present ? "Energy saver" : "Power mode"
                            active: Power.profile === "Saver"
                            onClicked: Power.cycleProfile()
                        }

                        Toggle {
                            key: "night"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: "nightlight"
                            title: "Night light"
                            active: Settings.night
                            more: "preferences"
                            onClicked: Settings.night = !Settings.night
                        }

                        Toggle {
                            key: "dnd"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: Settings.dnd ? "notifications_off" : "notifications"
                            title: "Do not disturb"
                            active: Settings.dnd
                            onClicked: Settings.dnd = !Settings.dnd
                        }

                        Toggle {
                            key: "dark"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: "dark_mode"
                            title: "Dark mode"
                            active: Theme.mode === "dark"
                            onClicked: Quickshell.execDetached(["igris", "mode"])
                        }

                        Toggle {
                            key: "awake"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: "coffee"
                            title: "Stay awake"
                            active: Display.awake
                            onClicked: Display.awake = !Display.awake
                        }

                        Toggle {
                            key: "keyboard"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: "keyboard"
                            title: Keyboard.layout && Keyboard.layout !== "Unknown" ? Keyboard.layout : "Keyboard"
                            onClicked: Keyboard.next()
                        }

                        Toggle {
                            key: "airplane"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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
                            icon: "flight"
                            title: "Airplane mode"
                            active: quick.airplane
                            onClicked: flipRadios.running = true
                        }

                        Toggle {
                            key: "vpn"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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

                        Toggle {
                            key: "access"
                            visible: quick.shows(key)
                            editing: quick.editing
                            chosen: Settings.quickTiles.includes(key)
                            onFlip: quick.flip(key)
                            x: quick.slot(key).x
                            y: quick.slot(key).y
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

                        Slider {
                            width: parent.width - 32
                            icon: Audio.icon
                            value: Audio.muted ? 0 : Audio.volume
                            onMoved: v => Audio.setVolume(v)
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
                    radius: Theme.size.overlay
                    color: Theme.alpha(Theme.c.surfaceContainerLowest, 0.5)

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
                            icon: "screenshot_region"
                            onClicked: Panels.toggle("capture")
                        }

                        Button {
                            icon: "content_paste"
                            onClicked: Panels.toggle("clipboard")
                        }

                        Button {
                            icon: "settings"
                            onClicked: Panels.toggle("preferences")
                        }
                    }
                }
            }
        }
    }
}
