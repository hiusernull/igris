pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root

    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var active: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property real strength: active?.signalStrength ?? 0
    readonly property bool online: wired !== null || active !== null

    readonly property string label: wired ? "Ethernet" : active ? active.name : Networking.wifiEnabled ? "Disconnected" : "Wi-Fi off"
    readonly property string icon: wired ? "lan" : !Networking.wifiEnabled ? "wifi_off" : !active ? "signal_wifi_bad" : strength > 0.66 ? "network_wifi" : strength > 0.33 ? "network_wifi_2_bar" : "network_wifi_1_bar"

    function toggleWifi() {
        Networking.wifiEnabled = !Networking.wifiEnabled;
    }
}
