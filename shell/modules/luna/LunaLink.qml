import QtQuick
import Quickshell
import Quickshell.Networking
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunanet"
    when: Theme.layout === "luna"
    dim: false

    content: FocusScope {
        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()
        Keys.onReturnPressed: Panels.settings("network")
        Keys.onEnterPressed: Panels.settings("network")

        LunaBox {
            title: "Network Connections"
            boxWidth: 292
            boxHeight: 132
            task: true
            position: Panels.at

            Text {
                width: parent.width
                elide: Text.ElideRight
                text: Net.online ? Net.label : Net.wifi ? "Not connected" : "No active network connection"
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: 6

                LunaButton {
                    visible: !!Net.wifi
                    label: Networking.wifiEnabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on"
                    onClicked: Net.toggleWifi()
                }

                LunaButton {
                    label: "Network Settings"
                    onClicked: Panels.settings("network")
                }
            }
        }
    }
}
