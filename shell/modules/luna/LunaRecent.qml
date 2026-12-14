import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunarecent"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property int index: 0
        property string problem: ""

        function open(file) {
            if (!file)
                return;
            opener.command = ["igris", "open", file.path];
            opener.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: {
            Recent.refresh();
            forceActiveFocus();
        }
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: if (Recent.files.length > 0)
            index = (index + Recent.files.length - 1) % Recent.files.length
        Keys.onDownPressed: if (Recent.files.length > 0)
            index = (index + 1) % Recent.files.length
        Keys.onReturnPressed: open(Recent.files[index])
        Keys.onEnterPressed: open(Recent.files[index])

        Process {
            id: opener

            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code === 0)
                    Panels.close();
                else
                    scope.problem = errors.text.trim() || "Could not open that document";
            }
        }

        LunaBox {
            title: "My Recent Documents"
            boxWidth: 460
            boxHeight: 340

            Text {
                id: status

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: scope.problem !== "" ? scope.problem : Recent.files.length === 0 ? "No documents have been opened recently" : Recent.files.length + " documents"
                color: scope.problem !== "" ? "#7a1a1a" : Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                id: list

                anchors.top: status.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                clip: true
                model: Recent.files
                currentIndex: scope.index
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index
                    width: list.width
                    height: 36
                    radius: 2
                    color: scope.index === index ? Luna.highlight : "transparent"

                    Text {
                        id: name

                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.top: parent.top
                        anchors.topMargin: 2
                        text: row.modelData.name
                        color: scope.index === row.index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    Text {
                        anchors.left: name.left
                        anchors.right: name.right
                        anchors.top: name.bottom
                        text: Recent.ago(row.modelData.at)
                        color: scope.index === row.index ? "#e7f0ff" : "#3d5a86"
                        font.family: Luna.face
                        font.pixelSize: Math.max(10, Luna.text - 1)
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            scope.index = row.index;
                            scope.open(row.modelData);
                        }
                    }
                }
            }
        }
    }
}
