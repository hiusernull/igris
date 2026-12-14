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
    property var proxy: ({
            url: "",
            skip: ""
        })
    property bool proxyOn: false
    property var hotspot: ({
            active: false,
            ssid: "",
            device: ""
        })
    readonly property var vpns: info.connections.filter(c => c.type === "vpn")
    readonly property var saved: info.connections.filter(c => c.type !== "vpn")
    readonly property var wired: info.devices.find(d => d.type === "ethernet") ?? null
    readonly property var current: info.devices.find(d => d.state === "connected") ?? null

    signal opened(string name)

    spacing: Theme.fluent ? 3 : 6

    function refresh() {
        read.running = true;
        spot.running = true;
        radios.running = true;
    }

    function act(args) {
        error = "";
        run.command = ["igris", "net"].concat(args);
        run.running = true;
    }

    Component.onCompleted: if (Theme.mac && visible) refresh()
    onVisibleChanged: if (visible)
        refresh()
    onSubChanged: {
        if (sub === "VPN")
            scan.running = true;
        if (sub === "Proxy")
            proxyRead.running = true;
    }

    Process {
        id: spot

        command: ["igris", "net", "hotspot"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.hotspot = JSON.parse(text);
                    if (spotName.text === "")
                        spotName.text = root.hotspot.ssid || Quickshell.env("USER") + "-igris";
                } catch (e) {}
            }
        }
    }

    Process {
        id: spotWrite

        stderr: StdioCollector {
            onStreamFinished: root.error = text.trim()
        }
        onExited: spot.running = true
    }

    function share(on) {
        error = "";
        spotWrite.command = on ? ["igris", "net", "hotspot", "on", spotName.text, spotKey.text] : ["igris", "net", "hotspot", "off"];
        spotWrite.running = true;
    }

    Process {
        id: proxyRead

        command: ["igris", "net", "proxy"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.proxy = JSON.parse(text);
                    root.proxyOn = root.proxy.url !== "";
                    const m = root.proxy.url.match(/^(\w+:\/\/[^:\/]+(?:\[[^\]]+\])?)(?::(\d+))?/);
                    address.text = m ? m[1] : "";
                    port.text = m && m[2] ? m[2] : "";
                    bypass.text = root.proxy.skip;
                } catch (e) {}
            }
        }
    }

    Process {
        id: proxyWrite

        stderr: StdioCollector {
            onStreamFinished: root.error = text.trim()
        }
        onExited: proxyRead.running = true
    }

    function saveProxy() {
        error = "";
        let url = address.text.trim();
        if (url !== "" && !/^\w+:\/\//.test(url))
            url = "http://" + url;
        if (port.text.trim() !== "")
            url += ":" + port.text.trim();
        proxyWrite.command = root.proxyOn && url !== "" ? ["igris", "net", "proxy", "set", url, bypass.text.trim() || "localhost,127.0.0.1"] : ["igris", "net", "proxy", "off"];
        proxyWrite.running = true;
    }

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
        spacing: Theme.fluent ? 3 : 6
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
            detail: Theme.mac && !Net.wifi ? "No wireless adapter" : "Connect, manage known networks, network type"
            onClicked: Panels.toggle("wifi")

            Switch {
                visible: !Theme.mac || !!Net.wifi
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
            visible: root.hotspot.device !== ""
            width: parent.width
            card: true
            icon: "wifi_tethering"
            title: "Mobile hotspot"
            detail: Theme.mac && !Net.wifi && !root.hotspot.active ? "A wireless adapter is required to share your connection." : root.hotspot.active ? "On, sharing as " + root.hotspot.ssid : "Off"
            onClicked: root.opened("Mobile hotspot")

            Icon {
                name: "chevron_right"
                size: 16
            }
        }

        Entry {
            width: parent.width
            card: true
            icon: "public"
            title: "Proxy"
            detail: "Proxy server for Wi-Fi and Ethernet connections"
            onClicked: root.opened("Proxy")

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
        spacing: Theme.fluent ? 3 : 6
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
                    spacing: Theme.fluent ? 3 : 6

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
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === "Advanced network settings"

        Label {
            bottomPadding: 4
            text: "Network adapters"
            font.weight: Font.DemiBold
        }

        Entry {
            visible: Theme.mac && !root.info.devices.length
            width: root.width
            card: true
            icon: "lan"
            title: "No network adapters available"
            interactive: false
            Button { text: "Refresh"; onClicked: root.refresh() }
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
            visible: !Theme.mac || root.info.devices.some(d => ["wifi", "ethernet"].includes(d.type))
            text: "Data usage since startup"
            font.weight: Font.DemiBold
        }

        Repeater {
            model: root.info.devices.filter(d => d.type === "wifi" || d.type === "ethernet")

            Entry {
                id: usage

                required property var modelData

                function size(bytes) {
                    const n = parseFloat(bytes) || 0;
                    return n >= 1073741824 ? (n / 1073741824).toFixed(2) + " GB" : (n / 1048576).toFixed(1) + " MB";
                }

                width: parent.width
                card: true
                icon: "data_usage"
                title: modelData.name
                detail: "Received " + size(received.text()) + " · Sent " + size(sent.text())
                interactive: false

                FileView {
                    id: received

                    path: "/sys/class/net/" + usage.modelData.name + "/statistics/rx_bytes"
                    printErrors: false
                }

                FileView {
                    id: sent

                    path: "/sys/class/net/" + usage.modelData.name + "/statistics/tx_bytes"
                    printErrors: false
                }

                Timer {
                    running: usage.visible
                    interval: 3000
                    repeat: true
                    onTriggered: {
                        received.reload();
                        sent.reload();
                    }
                }
            }
        }

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Saved networks"
            font.weight: Font.DemiBold
        }

        Label {
            visible: Theme.mac && !root.saved.length
            color: Theme.c.onSurfaceVariant
            text: "No saved networks"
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

    Column {
        width: root.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === "Proxy"

        Label {
            bottomPadding: 4
            text: "Manual proxy setup"
            font.weight: Font.DemiBold
        }

        Entry {
            width: root.width
            card: true
            icon: "public"
            title: "Use a proxy server"
            detail: "Applies to apps started after the change"
            interactive: false

            Switch {
                checked: root.proxyOn
                onToggled: value => {
                    root.proxyOn = value;
                    if (!value)
                        root.saveProxy();
                }
            }
        }

        Rectangle {
            visible: root.proxyOn
            width: root.width
            height: form.implicitHeight + 32
            radius: Theme.size.radius
            color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
            border.width: 1
            border.color: Theme.stroke

            Column {
                id: form

                x: 16
                y: 16
                width: parent.width - 32
                spacing: 8

                Row {
                    spacing: 12

                    Column {
                        spacing: 4

                        Label {
                            text: "Proxy IP address"
                        }

                        Field {
                            id: address

                            width: 260
                            placeholder: "http://proxy.example.com"
                        }
                    }

                    Column {
                        spacing: 4

                        Label {
                            text: "Port"
                        }

                        Field {
                            id: port

                            width: 90
                            placeholder: "8080"
                        }
                    }
                }

                Label {
                    text: "Use the proxy server except for addresses that start with the following entries. Use commas to separate entries."
                    width: parent.width
                    wrapMode: Text.WordWrap
                    color: Theme.c.onSurfaceVariant
                }

                Field {
                    id: bypass

                    width: parent.width
                    placeholder: "localhost,127.0.0.1"
                }

                Label {
                    visible: root.error !== ""
                    text: root.error
                    color: Theme.c.error
                }

                Button {
                    text: "Save"
                    active: true
                    onClicked: root.saveProxy()
                }
            }
        }
    }

    Column {
        width: root.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === "Mobile hotspot"

        Entry {
            width: root.width
            card: true
            icon: "wifi_tethering"
            title: "Mobile hotspot"
            detail: Theme.mac && !Net.wifi && !root.hotspot.active ? "A wireless adapter is required to share your connection." : root.hotspot.active ? "Sharing as " + root.hotspot.ssid : "Share my internet connection with other devices. Wi-Fi will disconnect while it is on."
            interactive: false

            Switch {
                visible: !Theme.mac || !!Net.wifi || root.hotspot.active
                checked: root.hotspot.active
                onToggled: value => root.share(value)
            }
        }

        Rectangle {
            width: root.width
            visible: !Theme.mac || !!Net.wifi || root.hotspot.active
            height: spotForm.implicitHeight + 32
            radius: Theme.size.radius
            color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
            border.width: 1
            border.color: Theme.stroke

            Column {
                id: spotForm

                x: 16
                y: 16
                width: parent.width - 32
                spacing: 8

                Label {
                    text: "Properties"
                    font.weight: Font.DemiBold
                }

                Label {
                    text: "Network name"
                }

                Field {
                    id: spotName

                    width: 300
                }

                Label {
                    text: "Network password (at least 8 characters)"
                }

                Field {
                    id: spotKey

                    width: 300
                    echo: TextInput.Password
                }

                Label {
                    visible: root.error !== ""
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: root.error
                    color: Theme.c.error
                }

                Button {
                    text: root.hotspot.active ? "Save and restart" : "Save and turn on"
                    active: true
                    enabled: spotName.text.length > 0 && spotKey.text.length >= 8
                    onClicked: root.share(true)
                }
            }
        }
    }
}
