import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunalog"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property bool armed: false
        property string problem: ""

        function leave() {
            if (power.running)
                return;
            if (!armed) {
                armed = true;
                disarm.restart();
                problem = "Choose Log Off again to leave the session";
                return;
            }
            power.command = ["swaymsg", "exit"];
            power.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Connections {
            target: Panels
            function onOpenChanged() {
                scope.armed = false;
                scope.problem = "";
                disarm.stop();
            }
        }
        Keys.onEscapePressed: Panels.close()
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) leave(); }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) leave(); }

        Timer {
            id: disarm
            interval: 4500
            onTriggered: {
                scope.armed = false;
                scope.problem = "";
            }
        }

        Process {
            id: power

            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code !== 0) {
                    scope.armed = false;
                    scope.problem = errors.text.trim() || "Log off could not be completed";
                }
            }
        }

        LunaBox {
            title: "Log Off Windows"
            boxWidth: 420
            boxHeight: 200

            Text {
                id: lead

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: "Save your work before logging off. Lock the computer to keep your programs open."
                color: Luna.ink
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Text {
                anchors.top: lead.bottom
                anchors.topMargin: 8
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
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                spacing: 12

                LunaButton {
                    label: "Lock Computer"
                    onClicked: Panels.locked = true
                }

                LunaButton {
                    label: "Log Off"
                    onClicked: scope.leave()
                }

                LunaButton {
                    label: "Cancel"
                    onClicked: Panels.close()
                }
            }
        }
    }
}
