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

        property string pending: ""

        function remember(value) {
            Settings.runHistory = [value].concat(Settings.runHistory.filter(t => t !== value)).slice(0, 12);
        }

        function go() {
            if (opener.running)
                return;
            const text = line.text.trim();
            if (!text) {
                problem = "Type a program, folder, document or website";
                return;
            }
            problem = "";
            const alias = text.toLowerCase();
            const panel = ({control: "lunapanel", taskmgr: "taskmgr", winver: "lunaabout", "desk.cpl": "lunadisplay", "timedate.cpl": "lunadate"})[alias];
            if (typeof panel === "string") {
                remember(text);
                Panels.toggle(panel);
                return;
            }
            pending = text;
            opener.command = ["igris", "open", alias === "cmd" ? "foot" : alias === "explorer" ? Places.home : text];
            opener.running = true;
        }

        RunChooser {
            id: chooser
            field: line
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: line.forceActiveFocus()
        Keys.onEscapePressed: history.expanded ? history.expanded = false : Panels.close()

        Process {
            id: opener

            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code === 0) {
                    scope.remember(scope.pending);
                    Panels.close();
                } else
                    scope.problem = errors.text.trim() || "That command could not be started";
            }
        }

        LunaBox {
            visible: !chooser.visible
            title: "Run"
            boxWidth: 386
            task: true
            boxHeight: (scope.problem === "" ? 168 : 196) + history.height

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
                    anchors.rightMargin: 26
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Luna.ink
                    selectionColor: Luna.highlight
                    selectedTextColor: "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    text: Settings.runHistory[0] ?? ""
                    Component.onCompleted: selectAll()
                    onTextChanged: scope.problem = ""
                    onTextEdited: history.expanded = false
                    Keys.onDownPressed: history.move(1)
                    Keys.onUpPressed: history.move(-1)
                    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) scope.go(); }
                    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) scope.go(); }
                }

                LunaButton {
                    anchors.right: parent.right
                    anchors.rightMargin: 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 22
                    label: "▾"
                    enabled: history.count > 0
                    onClicked: {
                        history.expanded = !history.expanded;
                        line.forceActiveFocus();
                    }
                }
            }

            RunHistory {
                id: history
                field: line
                anchors.top: field.bottom
                anchors.left: field.left
                width: field.width
            }

            Text {
                anchors.top: history.bottom
                maximumLineCount: 2
                elide: Text.ElideRight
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
                    enabled: !!line.text.trim() && !opener.running
                    onClicked: scope.go()
                }

                LunaButton {
                    label: "Cancel"
                    onClicked: Panels.close()
                }

                LunaButton {
                    label: "Browse..."
                    onClicked: {
                        history.expanded = false;
                        chooser.open();
                    }
                }
            }
        }
    }
}
