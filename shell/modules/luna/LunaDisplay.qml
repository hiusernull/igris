import QtQuick
import Quickshell
import Quickshell.I3
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunadisplay"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        readonly property var screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
        readonly property string wallpaper: Theme.wallpaper || ""

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()

        LunaBox {
            title: "Display Properties"
            boxWidth: 460
            boxHeight: 280

            Text {
                id: theme

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: "Theme: Luna\nFont: " + Luna.face + "\nScreen: " + (scope.screen ? scope.screen.name + "  " + scope.screen.width + " × " + scope.screen.height : "No screen")
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
                lineHeight: 1.4
            }

            Text {
                id: wall

                anchors.top: theme.bottom
                anchors.topMargin: 12
                anchors.left: parent.left
                anchors.right: parent.right
                text: scope.wallpaper === "" ? "No wallpaper is set. The desktop color stays in place." : "Wallpaper stays on the current file."
                color: Luna.ink
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Text {
                anchors.top: wall.bottom
                anchors.topMargin: 6
                anchors.left: parent.left
                anchors.right: parent.right
                visible: scope.wallpaper !== ""
                text: scope.wallpaper
                color: "#3d5a86"
                elide: Text.ElideMiddle
                font.family: Luna.face
                font.pixelSize: Math.max(10, Luna.text - 1)
            }

            Row {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: 6

                LunaButton {
                    label: "Themes"
                    onClicked: Panels.settings("themes")
                }

                LunaButton {
                    label: "Desktop"
                    onClicked: Panels.toggle("walls")
                }

                LunaButton {
                    label: "Settings"
                    onClicked: Panels.settings("display")
                }
            }

            LunaButton {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                label: "OK"
                onClicked: Panels.close()
            }
        }
    }
}
