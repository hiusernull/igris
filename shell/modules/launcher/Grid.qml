import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: Theme.style === "macos" ? "apps" : "launcher"
    when: Theme.style === "macos" || Theme.style === "gnome"

    content: FocusScope {
        id: scope

        readonly property bool mac: Theme.style === "macos"
        readonly property var apps: Search.apps.slice().sort((a, b) => a.name.localeCompare(b.name))
        readonly property var shown: input.text.trim() === "" ? apps : Search.find(input.text, 60)

        focus: true
        Keys.onEscapePressed: Panels.close()

        Rectangle {
            anchors.fill: parent
            radius: Theme.size.radius
            color: scope.mac ? Theme.alpha(Theme.c.surface, 0.6) : Theme.alpha("#000000", 0.82)

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.close()
            }
        }

        Rectangle {
            id: field

            anchors.horizontalCenter: parent.horizontalCenter
            y: 36
            width: scope.mac ? 260 : 380
            height: scope.mac ? 32 : 42
            radius: scope.mac ? 8 : height / 2
            color: scope.mac ? Theme.alpha(Theme.c.onSurface, 0.12) : Theme.alpha("#ffffff", 0.12)
            border.width: input.activeFocus ? 2 : 0
            border.color: Theme.alpha(Theme.c.primary, 0.7)

            Icon {
                id: glass

                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 18
                color: Theme.c.onSurfaceVariant
            }

            TextInput {
                id: input

                anchors.left: glass.right
                anchors.right: parent.right
                anchors.leftMargin: 8
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                focus: true
                clip: true
                color: Theme.c.onSurface
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body + 1
                horizontalAlignment: scope.mac && text === "" ? TextInput.AlignHCenter : TextInput.AlignLeft
                Keys.onReturnPressed: Search.accept(text, scope.shown[0])
                Keys.onDownPressed: grid.forceActiveFocus()
                Component.onCompleted: {
                    text = Panels.query;
                    Panels.query = "";
                }

                Label {
                    visible: input.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: scope.mac ? "Search" : "Type to search"
                    color: Theme.c.onSurfaceVariant
                }
            }
        }

        Label {
            visible: Search.answer(input.text) !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: field.bottom
            anchors.topMargin: 14
            text: "= " + Search.answer(input.text) + "   Enter to copy"
            font.pixelSize: Theme.font.title
        }

        GridView {
            id: grid

            readonly property int columns: Math.max(scope.mac ? 1 : 4, Math.min(scope.mac ? 7 : 8, Math.floor(parent.width * 0.8 / cellWidth)))

            anchors.top: field.bottom
            anchors.topMargin: 40
            anchors.bottom: parent.bottom
            anchors.bottomMargin: scope.mac ? 80 : 20
            anchors.horizontalCenter: parent.horizontalCenter
            width: columns * cellWidth
            cellWidth: scope.mac ? 150 : 140
            cellHeight: scope.mac ? 140 : 132
            clip: true
            model: scope.shown
            keyNavigationEnabled: true
            boundsBehavior: Flickable.StopAtBounds
            Keys.onReturnPressed: Search.launch(scope.shown[currentIndex])

            delegate: Item {
                id: cell

                required property var modelData
                required property int index

                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 6
                    radius: scope.mac ? 14 : 16
                    color: grid.activeFocus && grid.currentIndex === cell.index ? Theme.alpha(Theme.c.onSurface, 0.14) : area.containsMouse && !scope.mac ? Theme.alpha("#ffffff", 0.1) : "transparent"
                }

                IconImage {
                    id: art

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 14
                    implicitSize: scope.mac ? 76 : 64
                    asynchronous: true
                    visible: !cell.modelData.glyph && !cell.modelData.emoji
                    source: visible ? Quickshell.iconPath(cell.modelData.icon ?? "", "application-x-executable") : ""
                    scale: area.pressed ? 0.9 : area.containsMouse && scope.mac ? 1.06 : 1

                    Behavior on scale {
                        NumberAnimation {
                            duration: 140
                        }
                    }
                }

                Text {
                    visible: !art.visible
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 14
                    width: art.implicitSize
                    height: art.implicitSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: cell.modelData.emoji ?? cell.modelData.glyph ?? ""
                    font.family: cell.modelData.emoji ? "Noto Color Emoji" : Theme.font.icon
                    font.pixelSize: 48
                    color: Theme.c.primary
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: art.bottom
                    anchors.topMargin: 8
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    text: cell.modelData.name
                    elide: Text.ElideRight
                    color: scope.mac ? Theme.c.onSurface : "#ffffff"
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.body
                    font.weight: scope.mac ? Font.Normal : Font.Medium
                }

                MouseArea {
                    id: area

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Search.launch(cell.modelData)
                }
            }
        }
    }
}
