import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "bluetooth"

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property bool on: adapter?.enabled ?? false
            readonly property var devices: (adapter?.devices.values ?? []).filter(d => d.paired || d.name).slice().sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
            property var pending: null
            property var rejected: null
            property bool scanning: false

            function completePair() {
                const device = pending;
                if (!device || !device.paired)
                    return;
                pending = null;
                finish.stop();
                device.trusted = true;
                if (!device.connected && device.state !== BluetoothDeviceState.Connecting)
                    device.connect();
            }

            function choose(device) {
                if (!on || !device || (pending && pending !== device))
                    return;
                rejected = null;
                if (device.pairing) {
                    pending = null;
                    finish.stop();
                    device.cancelPair();
                } else if (device.connected) {
                    device.disconnect();
                } else if (device.paired) {
                    device.connect();
                } else {
                    pending = device;
                    finish.stop();
                    device.pair();
                    if (pending && !device.pairing)
                        finish.restart();
                }
            }

            function status(device) {
                if (device.pairing)
                    return "Pairing · Select to cancel";
                if (device === rejected && !device.paired)
                    return "Pairing failed · Select to retry";
                if (device.state === BluetoothDeviceState.Connecting)
                    return "Connecting";
                if (device.state === BluetoothDeviceState.Disconnecting)
                    return "Disconnecting";
                if (device.connected)
                    return device.batteryAvailable ? "Connected · " + Math.round(device.battery * 100) + "%" : "Connected";
                return device.paired ? "Paired" : "";
            }

            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Theme.fluent ? 360 : Theme.mac ? Math.min(376, parent.width) : 400
            height: Math.min(parent.height - (Theme.mac ? 84 : 0), column.implicitHeight + Theme.size.pad * 2)
            focus: true
            onOnChanged: if (!on) {
                pending = null;
                rejected = null;
                scanning = false;
                finish.stop();
            }
            Component.onDestruction: if (scanning && adapter?.discovering)
                adapter.discovering = false

            Timer {
                id: finish
                interval: 180
                onTriggered: {
                    if (!panel.pending || panel.pending.pairing)
                        return;
                    if (panel.pending.paired)
                        panel.completePair();
                    else {
                        panel.rejected = panel.pending;
                        panel.pending = null;
                    }
                }
            }

            Connections {
                target: panel.pending
                function onPairedChanged() {
                    panel.completePair();
                }
                function onPairingChanged() {
                    if (panel.pending && !panel.pending.pairing)
                        finish.restart();
                }
            }

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: 4

                Header {
                    width: parent.width
                    title: "Bluetooth"
                    back: "dashboard"
                    detail: !panel.adapter ? "No adapter" : !panel.on ? "Off" : panel.adapter.discovering ? "Searching" : panel.adapter.name

                    Button {
                        visible: panel.on
                        anchors.verticalCenter: parent.verticalCenter
                        icon: panel.adapter?.discovering ? "stop" : "search"
                        active: panel.adapter?.discovering ?? false
                        onClicked: {
                            panel.scanning = !panel.adapter.discovering;
                            panel.adapter.discovering = panel.scanning;
                        }
                    }

                    Switch {
                        visible: panel.adapter !== null
                        anchors.verticalCenter: parent.verticalCenter
                        checked: panel.on
                        onToggled: value => panel.adapter.enabled = value
                    }
                }

                ListView {
                    width: parent.width
                    height: Math.min(contentHeight, Theme.mac ? Math.max(56, Math.min(panel.parent.height - 208, 420)) : 420)
                    visible: panel.on
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: panel.devices

                    delegate: Entry {
                        id: item

                        required property var modelData

                        width: ListView.view.width
                        icon: modelData.connected ? "bluetooth_connected" : "bluetooth"
                        title: modelData.name || modelData.address
                        detail: panel.status(modelData)
                        highlight: modelData.connected
                        interactive: !panel.pending || panel.pending === modelData
                        onClicked: panel.choose(modelData)

                        IconImage {
                            visible: item.modelData.icon !== ""
                            implicitSize: 20
                            source: Quickshell.iconPath(item.modelData.icon, true)
                            anchors.verticalCenter: parent.verticalCenter
                        }

                        Button {
                            visible: item.modelData.paired
                            icon: "delete"
                            iconSize: 16
                            implicitWidth: 28
                            implicitHeight: 28
                            anchors.verticalCenter: parent.verticalCenter
                            onClicked: item.modelData.forget()
                        }
                    }
                }

                Label {
                    visible: panel.on && panel.devices.length === 0
                    width: parent.width
                    padding: 6
                    text: "No devices. Press search to scan."
                    color: Theme.c.onSurfaceVariant
                }

                Button {
                    visible: Theme.mac || Theme.fluent
                    text: Theme.mac ? "Bluetooth Settings…" : "More Bluetooth settings"
                    onClicked: Panels.settings("bluetooth")
                }
            }
        }
    }
}
