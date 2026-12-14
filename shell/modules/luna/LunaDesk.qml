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
                            if (mouse.button === Qt.RightButton)
                                desk.open(icon.modelData.place);
                        }
                        onDoubleClicked: desk.open(icon.modelData.place)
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
