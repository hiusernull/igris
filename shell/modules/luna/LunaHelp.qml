import QtQuick
import Quickshell
import Quickshell.Io
import "../../lib/keys.js" as Parser
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "keys"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property int index: 0
        readonly property var keys: Parser.parse(common.text() + "\n" + profile.text())

        FileView {
            id: common

            path: (Quickshell.env("XDG_CONFIG_HOME") || Places.home + "/.config") + "/sway/config"
            printErrors: false
        }

        FileView {
            id: profile

            path: Theme.state + "/igris/generated/keys"
            printErrors: false
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: if (keys.length) index = (index + keys.length - 1) % keys.length
        Keys.onDownPressed: if (keys.length) index = (index + 1) % keys.length

        LunaBox {
            title: "Help and Support"
            boxWidth: 580
            boxHeight: 380

            Text {
                id: lead

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: "Keyboard shortcuts"
                color: Luna.ink
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                anchors.top: lead.bottom
                anchors.topMargin: 10
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                clip: true
                model: scope.keys
                currentIndex: scope.index
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 28
                    radius: 2
                    color: scope.index === index ? Luna.highlight : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 252
                        text: modelData.keys
                        color: scope.index === index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                        font.bold: true
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 268
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.text
                        color: scope.index === index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }
                }
            }
        }
    }
}
