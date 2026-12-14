import QtQuick
import Quickshell
import Quickshell.Networking
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "wifi"

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var device: Net.wifi
            readonly property var networks: (device?.networks.values ?? []).slice().sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength))
            property var target: null
            property string failure: ""

            function secured(network) {
                return network.security !== WifiSecurityType.Open && network.security !== WifiSecurityType.Owe;
            }

            function choose(network) {
                failure = "";
                if (network.connected) {
                    target = target === network ? null : network;
                } else if (network.known || !secured(network)) {
                    target = null;
                    network.connect();
                } else {
                    target = network;
                }
            }

            function strength(network) {
                const s = network.signalStrength;
                return s > 0.75 ? "network_wifi" : s > 0.5 ? "network_wifi_3_bar" : s > 0.25 ? "network_wifi_2_bar" : "network_wifi_1_bar";
            }

            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Theme.fluent ? 360 : Theme.mac ? Math.min(376, parent.width) : 400
            height: Math.min(parent.height - (Theme.mac ? 84 : 0), column.implicitHeight + Theme.size.pad * 2)
            focus: true
            Component.onCompleted: if (device)
                device.scannerEnabled = true
            Component.onDestruction: if (device)
                device.scannerEnabled = false

            Connections {
                target: panel.target

                function onConnectionFailed(reason) {
                    panel.failure = ConnectionFailReason.toString(reason);
                }
            }

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: 4

                Header {
                    width: parent.width
                    title: "Wi-Fi"
                    back: "dashboard"
                    detail: Net.wired ? "Ethernet connected" : Net.active ? "Connected to " + Net.active.name : Networking.wifiEnabled ? "Not connected" : "Off"

                    Switch {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: panel.device !== null
                        checked: Networking.wifiEnabled
                        onToggled: value => Networking.wifiEnabled = value
                    }
                }

                Label {
                    visible: !panel.device
                    width: parent.width
                    text: "No wireless device"
                    color: Theme.c.onSurfaceVariant
                    padding: 6
                }

                ListView {
                    width: parent.width
                    height: Math.min(contentHeight, Theme.mac ? Math.max(56, Math.min(panel.parent.height - 208, 420)) : 420)
                    visible: Networking.wifiEnabled && panel.device !== null
                    clip: true
                    spacing: 2
                    boundsBehavior: Flickable.StopAtBounds
                    model: panel.networks

                    delegate: Column {
                        id: item

                        required property var modelData
                        readonly property bool open: panel.target === modelData

                        width: ListView.view.width
                        spacing: 4

                        Entry {
                            width: parent.width
                            icon: panel.strength(item.modelData)
                            title: item.modelData.name
                            highlight: item.modelData.connected
                            detail: item.modelData.stateChanging ? ConnectionState.toString(item.modelData.state) : item.modelData.connected ? "Connected" : item.modelData.known ? "Saved" : ""
                            onClicked: panel.choose(item.modelData)

                            Icon {
                                visible: panel.secured(item.modelData)
                                name: "lock"
                                size: 16
                                color: Theme.c.onSurfaceVariant
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        Rectangle {
                            visible: item.open && !item.modelData.connected
                            width: parent.width
                            height: Theme.fluent ? 36 : 44
                            radius: Theme.fluent ? Theme.size.control : Theme.size.round
                            color: Theme.c.surfaceContainerHigh
                            border.width: 1
                            border.color: panel.failure ? Theme.c.error : Theme.c.primary

                            TextInput {
                                id: psk

                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 52
                                verticalAlignment: TextInput.AlignVCenter
                                echoMode: TextInput.Password
                                color: Theme.c.onSurface
                                font.family: Theme.font.sans
                                font.pixelSize: Theme.font.body
                                focus: item.open
                                onVisibleChanged: if (visible) {
                                    text = "";
                                    forceActiveFocus();
                                }
                                onAccepted: if (text.length >= 8)
                                    item.modelData.connectWithPsk(text)
                                Keys.onEscapePressed: panel.target = null

                                Label {
                                    visible: !psk.text
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: panel.failure || "Password"
                                    color: panel.failure ? Theme.c.error : Theme.c.onSurfaceVariant
                                }
                            }

                            Button {
                                anchors.right: parent.right
                                anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                icon: "arrow_forward"
                                active: psk.text.length >= 8
                                onClicked: if (psk.text.length >= 8)
                                    item.modelData.connectWithPsk(psk.text)
                            }
                        }

                        Row {
                            visible: item.open && item.modelData.connected
                            spacing: 6
                            leftPadding: 46

                            Button {
                                icon: "link_off"
                                text: "Disconnect"
                                onClicked: {
                                    item.modelData.disconnect();
                                    panel.target = null;
                                }
                            }

                            Button {
                                icon: "delete"
                                text: "Forget"
                                onClicked: {
                                    item.modelData.forget();
                                    panel.target = null;
                                }
                            }
                        }
                    }
                }

                Button {
                    icon: Theme.fluent ? "" : "settings_ethernet"
                    text: Theme.mac ? "Network Settings…" : Theme.fluent ? "More Wi-Fi settings" : "Advanced"
                    onClicked: {
                        if (Theme.mac || Theme.fluent) {
                            Panels.settings("network");
                        } else {
                            Panels.close();
                            Quickshell.execDetached(["nm-connection-editor"]);
                        }
                    }
                }
            }
        }
    }
}
