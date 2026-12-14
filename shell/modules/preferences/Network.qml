import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property string sub: ""
    property var info: ({
            connections: [],
            devices: []
        })
    property var files: []
    property bool airplane: false
    property string error: ""
    readonly property var vpns: info.connections.filter(c => c.type === "vpn")
    readonly property var saved: info.connections.filter(c => c.type !== "vpn")
    readonly property var wired: info.devices.find(d => d.type === "ethernet") ?? null
    readonly property var current: info.devices.find(d => d.state === "connected") ?? null

    signal opened(string name)

    spacing: 6

    function refresh() {
        read.running = true;
        radios.running = true;
    }

    function act(args) {
        error = "";
        run.command = ["igris", "net"].concat(args);
        run.running = true;
    }

    onVisibleChanged: if (visible)
        refresh()
    onSubChanged: if (sub === "VPN")
        scan.running = true

    Timer {
        running: root.visible
        interval: 5000
        repeat: true
        onTriggered: read.running = true
    }

    Process {
        id: read

        command: ["igris", "net"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.info = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: radios

        command: ["igris", "airplane"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.airplane = JSON.parse(text).on;
                } catch (e) {}
            }
        }
    }

    Process {
        id: flip

        command: ["igris", "airplane", "toggle"]
        onExited: radios.running = true
    }

    Process {
        id: scan

        command: ["igris", "net", "files"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.files = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: run

        stderr: StdioCollector {
            onStreamFinished: root.error = text.trim()
        }
        onExited: read.running = true
    }

    Column {
        width: root.width
        spacing: 6
        visible: root.sub === ""

        Entry {
            width: parent.width
            card: true
            icon: Net.icon
            title: Net.wired ? "Ethernet" : Net.active ? Net.active.name : "Not connected"
            detail: Net.online ? "Connected, secured" + (root.current?.address ? " · IPv4 " + root.current.address : "") : Networking.wifiEnabled ? "No network" : "Wi-Fi is off"
            interactive: false
        }

        Entry {
            width: parent.width
            card: true
            icon: "wifi"
            title: "Wi-Fi"
            detail: "Connect, manage known networks, network type"
            onClicked: Panels.toggle("wifi")

            Switch {
                checked: Networking.wifiEnabled
                onToggled: Net.toggleWifi()
            }
        }

        Entry {
            visible: root.wired !== null
            width: parent.width
            card: true
            icon: "lan"
            title: "Ethernet"
            detail: root.wired?.state === "connected" ? "Connected · IPv4 " + root.wired.address : root.wired?.state === "unavailable" ? "Cable unplugged" : "Not connected"
            interactive: false
        }

        Entry {
            width: parent.width
            card: true
            icon: "shield"
            title: "VPN"
            detail: root.vpns.some(v => v.active) ? "Connected to " + root.vpns.find(v => v.active).name : "Add, connect, manage"
            onClicked: root.opened("VPN")

            Icon {
                name: "chevron_right"
                size: 16
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: "airplanemode_active"
            title: "Airplane mode"
            detail: "Stop all wireless communication"
            interactive: false

            Switch {
                checked: root.airplane
                onToggled: flip.running = true
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: "settings"
            title: "Advanced network settings"
            detail: "View all network adapters, saved networks"
            onClicked: root.opened("Advanced network settings")

            Icon {
                name: "chevron_right"
                size: 16
            }
        }
    }

    Column {
        width: root.width
        spacing: 6
        visible: root.sub === "VPN"

        Entry {
            width: parent.width
            card: true
            icon: "shield"
            title: "VPN connections"
            detail: root.vpns.length ? root.vpns.length + (root.vpns.length === 1 ? " connection" : " connections") : "No VPN connections yet"
            interactive: false
        }

        Repeater {
            model: root.vpns

            Entry {
                required property var modelData

                width: parent.width
                card: true
                icon: "vpn_key"
                title: modelData.name
                detail: modelData.active ? "Connected" : "Not connected"
                interactive: false

                Row {
                    spacing: 6

                    Button {
                        text: modelData.active ? "Disconnect" : "Connect"
                        active: !modelData.active
                        onClicked: root.act([modelData.active ? "down" : "up", modelData.uuid])
                    }

                    Button {
                        text: "Remove"
                        onClicked: root.act(["forget", modelData.uuid])
                    }
                }
            }
        }

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Add a VPN"
            font.weight: Font.DemiBold
        }

        Entry {
            visible: root.files.length === 0
            width: parent.width
            card: true
            icon: "download"
            title: "No VPN files found"
            detail: "Save an OpenVPN (.ovpn) or WireGuard (.conf) file to Downloads, Documents or Desktop"
            interactive: false

            Button {
                text: "Refresh"
                onClicked: scan.running = true
            }
        }

        Repeater {
            model: root.files

            Entry {
                required property string modelData

                width: parent.width
                card: true
                icon: "description"
                title: modelData.split("/").pop()
                detail: modelData.toLowerCase().endsWith(".ovpn") ? "OpenVPN" : "WireGuard"
                interactive: false

                Button {
                    text: "Add"
                    active: true
                    onClicked: root.act(["import", modelData])
                }
            }
        }

        Label {
            visible: root.error !== ""
            width: parent.width
            wrapMode: Text.Wrap
            text: root.error
            color: Theme.c.error
        }
    }

    Column {
        width: root.width
        spacing: 6
        visible: root.sub === "Advanced network settings"

        Label {
            bottomPadding: 4
            text: "Network adapters"
            font.weight: Font.DemiBold
        }

        Repeater {
            model: root.info.devices

            Entry {
                required property var modelData

                readonly property bool up: modelData.state === "connected"

                width: parent.width
                card: true
                icon: modelData.type === "wifi" ? "wifi" : modelData.type === "ethernet" ? "lan" : "devices"
                title: (modelData.type === "wifi" ? "Wi-Fi" : modelData.type === "ethernet" ? "Ethernet" : "Adapter") + " · " + modelData.name
                detail: up ? modelData.connection + (modelData.address ? " · " + modelData.address : "") : modelData.state.charAt(0).toUpperCase() + modelData.state.slice(1)
                interactive: false

                Button {
                    visible: modelData.state !== "unavailable"
                    text: up ? "Disable" : "Enable"
                    onClicked: root.act(["device", up ? "disconnect" : "connect", modelData.name])
                }
            }
        }

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Saved networks"
            font.weight: Font.DemiBold
        }

        Repeater {
            model: root.saved

            Entry {
                required property var modelData

                width: parent.width
                card: true
                icon: modelData.type === "wifi" ? "wifi" : modelData.type === "ethernet" ? "lan" : "devices"
                title: modelData.name
                detail: modelData.active ? "Connected" : "Saved"
                interactive: false

                Button {
                    text: "Forget"
                    onClicked: root.act(["forget", modelData.uuid])
                }
            }
        }

        Label {
            visible: root.error !== ""
            width: parent.width
            wrapMode: Text.Wrap
            text: root.error
            color: Theme.c.error
        }
    }
}
