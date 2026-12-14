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
        Keys.onReturnPressed: Net.toggleWifi()
        Keys.onEnterPressed: Net.toggleWifi()

        Rectangle {
            anchors.bottom: parent.bottom
            x: Math.max(8, Math.min(Panels.at - width + 16, parent.width - width - 8))
            width: 240
            height: 108
            color: "#ece9d8"
            border.width: 2
            border.color: Luna.blueEdge

            Rectangle {
                id: caption

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 24
                gradient: Gradient {
                    GradientStop { position: 0; color: Luna.blueTop }
                    GradientStop { position: 1; color: Luna.blueBottom }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Network"
                    color: "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    font.bold: true
                }
            }

            Text {
                id: state

                anchors.top: caption.bottom
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                text: Net.online ? Net.label : "Not connected"
                color: Luna.ink
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Rectangle {
                anchors.top: state.bottom
                anchors.topMargin: 12
                anchors.horizontalCenter: parent.horizontalCenter
                width: 140
                height: 24
                radius: 2
                color: "#f7f4ea"
                border.width: 1
                border.color: "#8d8a7b"

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    text: Networking.wifiEnabled ? "Turn Wi-Fi off" : "Turn Wi-Fi on"
                    color: Luna.ink
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Net.toggleWifi()
                }
            }
        }
    }
}
