import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "run"
    when: Theme.layout === "luna"
    dim: false

    content: FocusScope {
        id: scope

        property string problem: ""

        function go() {
            const text = line.text.trim();
            if (!text) {
                problem = "Type a program, folder, document or website";
                return;
            }
            problem = "";
            const alias = text.toLowerCase();
            const panel = ({control: "lunapanel", taskmgr: "taskmgr", winver: "lunaabout", "desk.cpl": "lunadisplay", "timedate.cpl": "lunadate"})[alias];
            if (typeof panel === "string") {
                Panels.toggle(panel);
                return;
            }
            opener.command = ["igris", "open", alias === "cmd" ? "foot" : alias === "explorer" ? Places.home : text];
            opener.running = true;
        }

        function documents() {
            const path = Luna.place("documents");
            if (!path) {
                problem = "That folder is not available";
                return;
            }
            problem = "";
            opener.command = ["igris", "reveal", path];
            opener.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: line.forceActiveFocus()
        Keys.onEscapePressed: Panels.close()

        Process {
            id: opener

            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code === 0)
                    Panels.close();
                else
                    scope.problem = errors.text.trim() || "That command could not be started";
            }
        }

        LunaBox {
            title: "Run"
            boxWidth: 386
            task: true
            boxHeight: scope.problem === "" ? 168 : 196

            Text {
                id: prompt

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: "Type the name of a program, folder, document or website."
                color: Luna.ink
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Text {
                anchors.left: parent.left
                anchors.verticalCenter: field.verticalCenter
                text: "Open:"
                color: "black"
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Rectangle {
                id: field

                anchors.top: prompt.bottom
                anchors.topMargin: 12
                anchors.leftMargin: 45
                anchors.left: parent.left
                anchors.right: parent.right
                height: 26
                color: "#ffffff"
                border.width: 1
                border.color: "#7f9db9"

                TextInput {
                    id: line

                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Luna.ink
                    selectionColor: Luna.highlight
                    selectedTextColor: "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    Keys.onReturnPressed: scope.go()
                    Keys.onEnterPressed: scope.go()
                }
            }

            Text {
                anchors.top: field.bottom
                anchors.topMargin: 6
                anchors.left: parent.left
                anchors.right: parent.right
                visible: scope.problem !== ""
                text: scope.problem
                color: "#7a1a1a"
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: 8

                LunaButton {
                    label: "OK"
                    enabled: !!line.text.trim()
                    onClicked: scope.go()
                }

                LunaButton {
                    label: "Cancel"
                    onClicked: Panels.close()
                }

                LunaButton {
                    label: "My Documents"
                    onClicked: scope.documents()
                }
            }
        }
    }
}
