import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunahelp"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property int index: 0
        readonly property var keys: [
            { keys: "Super + Enter", name: "Open a terminal" },
            { keys: "Super", name: "Open the Start menu" },
            { keys: "Ctrl + Esc", name: "Open the Start menu" },
            { keys: "Super + E", name: "Open the personal folder" },
            { keys: "Super + R", name: "Open Run" },
            { keys: "Super + S", name: "Open Search" },
            { keys: "Super + F1", name: "Open Help and Support" },
            { keys: "Super + Ctrl + L", name: "Lock the session" },
            { keys: "Super + D", name: "Show the desktop" }
        ]

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: index = (index + keys.length - 1) % keys.length
        Keys.onDownPressed: index = (index + 1) % keys.length

        LunaBox {
            title: "Help and Support"
            boxWidth: 460
            boxHeight: 380

            Text {
                id: lead

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: "These keys belong to the Luna desktop. Window movement stays on the compositor bindings."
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
                        width: 150
                        text: modelData.keys
                        color: scope.index === index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                        font.bold: true
                    }

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 164
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name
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
