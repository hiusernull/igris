import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services

Variants {
    model: Theme.layout === "luna" ? Quickshell.screens : []

    PanelWindow {
        id: desk

        required property ShellScreen modelData
        property int picked: -1
        property bool menu: false
        property string problem: ""
        readonly property var icons: [
            { name: "My Documents", icon: "folder-documents", place: "documents" },
            { name: "My Computer", icon: "computer", place: "computer" },
            { name: "Recycle Bin", icon: "user-trash", place: "trash" }
        ]

        function open(place) {
            let path = "";
            if (place === "trash")
                path = "trash:///";
            else if (place === "computer")
                path = "/";
            else
                path = (Places.find(place) || {}).path || "";
            if (!path) {
                problem = "That folder is not available";
                return;
            }
            problem = "";
            opener.command = ["xdg-open", path];
            opener.running = true;
        }

        screen: modelData
        anchors.top: true
        anchors.bottom: true
        anchors.left: true
        implicitWidth: 150
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "igris-lunadesk"
        WlrLayershell.layer: WlrLayer.Bottom

        Process {
            id: opener

            onExited: code => {
                if (code !== 0)
                    desk.problem = "Could not open that folder";
            }
        }

        Column {
            x: 8
            y: 8
            spacing: 6

            Repeater {
                model: desk.icons

                Item {
                    id: icon

                    required property var modelData
                    required property int index
                    width: 132
                    height: 78

                    Rectangle {
                        anchors.fill: parent
                        radius: 2
                        color: desk.picked === icon.index ? "#0a246a" : "transparent"
                        opacity: 0.55
                    }

                    IconImage {
                        id: glyph

                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 4
                        implicitSize: 36
                        source: Quickshell.iconPath(icon.modelData.icon, "folder")
                    }

                    Text {
                        id: label

                        anchors.top: glyph.bottom
                        anchors.topMargin: 4
                        anchors.left: parent.left
                        anchors.right: parent.right
                        text: icon.modelData.name
                        color: "#ffffff"
                        style: Text.Outline
                        styleColor: "#001a44"
                        horizontalAlignment: Text.AlignHCenter
                        wrapMode: Text.Wrap
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            desk.picked = icon.index;
                            desk.menu = mouse.button === Qt.RightButton;
                            desk.problem = "";
                        }
                        onDoubleClicked: {
                            desk.menu = false;
                            desk.open(icon.modelData.place);
                        }
                    }
                }
            }

            Rectangle {
                visible: desk.menu
                width: 132
                height: 52
                color: "#ece9d8"
                border.width: 1
                border.color: Luna.blueEdge

                Column {
                    anchors.fill: parent

                    Rectangle {
                        width: parent.width
                        height: 26
                        color: openArea.containsMouse ? Luna.highlight : "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Open"
                            color: openArea.containsMouse ? "#ffffff" : Luna.ink
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                        }

                        MouseArea {
                            id: openArea

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                desk.menu = false;
                                if (desk.picked >= 0)
                                    desk.open(desk.icons[desk.picked].place);
                            }
                        }
                    }

                    Rectangle {
                        width: parent.width
                        height: 26
                        color: propArea.containsMouse ? Luna.highlight : "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Properties"
                            color: propArea.containsMouse ? "#ffffff" : Luna.ink
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                        }

                        MouseArea {
                            id: propArea

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                desk.menu = false;
                                Panels.open = "lunadisplay";
                            }
                        }
                    }
                }
            }

            Text {
                width: 132
                visible: desk.problem !== ""
                text: desk.problem
                color: "#ffffff"
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }
        }
    }
}
