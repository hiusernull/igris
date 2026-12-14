import QtQuick
import qs.theme

Item {
    id: root

    property string icon: ""
    property string title: ""
    property bool max: false

    property bool navigation: false
    property bool canGoBack: false

    signal back
    signal minimized
    signal closed
    signal toggled

    width: parent.width
    height: 40

    MouseArea {
        anchors.fill: parent
        onDoubleClicked: root.toggled()
    }

    Button {
        visible: root.navigation
        enabled: root.canGoBack
        opacity: enabled ? 1 : 0.4
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        icon: "arrow_back"
        onClicked: root.back()
    }

    Row {
        x: root.navigation ? 50 : Theme.style === "macos" ? 84 : 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 10

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.navigation
            name: root.icon
            size: 16
            color: Theme.c.primary
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.title
            font.pixelSize: Theme.font.small + 1
        }
    }

    Row {
        visible: Theme.style === "macos"
        x: 16
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8

        Repeater {
            model: [["#ff5f57", "close"], ["#febc2e", "close"], ["#28c840", "max"]]

            Rectangle {
                required property var modelData

                width: 12
                height: 12
                radius: 6
                color: modelData[0]

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.modelData[1] === "max" ? root.toggled() : root.closed()
                }
            }
        }
    }

    Row {
        visible: Theme.style !== "macos"
        anchors.right: parent.right
        height: parent.height

        Repeater {
            model: Theme.style === "gnome" ? [["close", "close"]] : (Theme.fluent ? [["remove", "min"]] : []).concat([[root.max ? "filter_none" : "crop_square", "max"], ["close", "close"]])

            Rectangle {
                id: control

                required property var modelData
                required property int index

                width: Theme.style === "gnome" ? 40 : 46
                height: parent.height
                radius: Theme.style === "gnome" ? 20 : 0
                topRightRadius: Theme.style !== "gnome" && modelData[1] === "close" ? Theme.size.overlay : radius
                color: !hit.containsMouse ? "transparent" : modelData[0] === "close" && Theme.style !== "gnome" ? "#c42b1c" : Theme.alpha(Theme.c.onSurface, 0.08)

                Icon {
                    anchors.centerIn: parent
                    name: control.modelData[0]
                    size: 16
                    color: hit.containsMouse && control.modelData[0] === "close" && Theme.style !== "gnome" ? "#ffffff" : Theme.c.onSurface
                }

                MouseArea {
                    id: hit

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: control.modelData[1] === "max" ? root.toggled() : control.modelData[1] === "min" ? root.minimized() : root.closed()
                }
            }
        }
    }
}
