import QtQuick
import Quickshell
import qs.services

ClassicDialog {
    id: panel
    title: "Control Panel"
    icon: "control"
    frameWidth: 598
    frameHeight: 453
    readonly property var tools: [
        ["Accessibility Options", "access", "access"],
        ["Add/Remove Programs", "programs", "apps/Installed apps"],
        ["Task Manager", "settings", "@taskmgr"],
        ["Date/Time", "time", "@classicDate"],
        ["Display", "desktop", "@classicDisplay"],
        ["Storage", "folder", "storage"],
        ["Keyboard", "keyboard", "time"],
        ["Mouse", "mouse", "bluetooth/Mouse"],
        ["Network and Dial-up Connections", "network", "network"],
        ["Power Options", "power", "power"],
        ["Regional Options", "globe", "time"],
        ["Sounds and Multimedia", "sound", "@audio"],
        ["System", "computer", "about"],
        ["Taskbar and Start Menu", "taskbar", "@classicOptions"],
        ["Users and Passwords", "users", "accounts"],
        ["Desktop Themes", "themes", "themes"]
    ]
    function open(index) {
        const key = tools[index][2];
        if (key.startsWith("@"))
            Panels.open = key.slice(1);
        else {
            Panels.close();
            Panels.settings(key);
        }
    }
    Keys.onReturnPressed: open(grid.currentIndex)
    Keys.onEnterPressed: open(grid.currentIndex)

    Row {
        x: 4
        y: 4
        spacing: 5
        ClassicButton { text: "Open"; onClicked: panel.open(grid.currentIndex) }
        ClassicButton { text: "Themes"; onClicked: panel.open(panel.tools.length - 1) }
        ClassicButton { text: "Help"; onClicked: Panels.open = "keys" }
    }
    ClassicText { x: 7; y: 35; text: "Address" }
    Bevel {
        x: 56
        y: 31
        width: parent.width - x - 4
        height: 21
        sunken: true
        face: "white"
        ClassicIcon { x: 4; y: 2; icon: "control" }
        ClassicText { x: 24; height: parent.height; text: panel.title }
    }

    Bevel {
        x: 3
        y: 56
        width: parent.width - 6
        height: parent.height - y - 25
        face: "white"
        sunken: true

        Rectangle {
            id: aside
            x: 2
            y: 2
            height: parent.height - 4
            width: panel.frameWidth <= panel.width ? 142 : 0
            visible: width > 0
            gradient: Gradient {
                GradientStop { position: 0; color: "#c9dcf2" }
                GradientStop { position: 0.52; color: "white" }
            }
            ClassicIcon { x: 13; y: 16; icon: "control"; size: 32 }
            ClassicText { x: 13; y: 52; font.bold: true; font.pixelSize: 17; text: "Control Panel" }
            Rectangle { x: 13; y: 78; width: 120; height: 2; color: "#f6ad28" }
            ClassicText {
                x: 13
                y: 92
                width: 118
                wrapMode: Text.WordWrap
                text: "Use the settings in Control Panel to personalize your computer.\n\nDouble-click an item to change its settings."
            }
        }

        GridView {
            id: grid
            x: aside.x + aside.width + 4
            y: 6
            width: parent.width - x - 3
            height: parent.height - 10
            cellWidth: Math.floor(width / Math.max(1, Math.floor(width / 83)))
            cellHeight: 81
            clip: true
            focus: true
            model: panel.tools

            delegate: Item {
                id: tile
                required property var modelData
                required property int index
                width: grid.cellWidth
                height: grid.cellHeight
                ClassicIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 3
                    size: 32
                    icon: tile.modelData[1]
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 38
                    width: Math.min(tile.width - 3, label.implicitWidth + 4)
                    height: label.height + 1
                    color: tile.GridView.isCurrentItem ? "#0a246a" : "white"
                    ClassicText {
                        id: label
                        width: parent.width - 4
                        x: 2
                        text: tile.modelData[0]
                        wrapMode: Text.Wrap
                        color: tile.GridView.isCurrentItem ? "white" : "black"
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: grid.currentIndex = tile.index
                    onDoubleClicked: panel.open(tile.index)
                }
            }
        }
    }

    Bevel {
        x: 3
        width: parent.width - 6
        height: 20
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        thin: true
        sunken: true
        ClassicText { x: 4; height: parent.height; text: panel.tools.length + " object(s)" }
    }
}
