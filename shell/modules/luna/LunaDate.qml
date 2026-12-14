import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunadate"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property string zone: ""
        property bool sync: false
        property bool known: false
        property string problem: ""

        property string job: "read"

        function load() {
            known = false;
            job = "read";
            clock.command = ["igris", "clock"];
            clock.running = true;
        }

        function apply(state) {
            problem = "";
            job = "sync";
            clock.command = ["igris", "clock", "sync", state];
            clock.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()

        SystemClock {
            id: now

            precision: SystemClock.Seconds
        }

        Process {
            id: clock

            command: ["igris", "clock"]
            running: true
            stdout: StdioCollector {
                id: out
            }
            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code !== 0) {
                    scope.problem = errors.text.trim() || "The system clock could not be read";
                    return;
                }
                if (scope.job === "sync") {
                    scope.load();
                    return;
                }
                try {
                    const data = JSON.parse(out.text);
                    scope.zone = data.zone || "";
                    scope.sync = !!data.sync;
                    scope.known = typeof data.sync === "boolean";
                    scope.problem = "";
                } catch (e) {
                    scope.problem = "The system clock could not be read";
                }
            }
        }

        LunaBox {
            title: "Date and Time Properties"
            boxWidth: 440
            boxHeight: scope.problem === "" ? 230 : 260

            Text {
                id: time

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                text: Qt.formatTime(now.date, Settings.clock24 ? "HH:mm:ss" : "h:mm:ss AP")
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text + 1
                font.bold: true
            }

            Text {
                id: zone

                anchors.top: time.bottom
                anchors.topMargin: 12
                anchors.left: parent.left
                anchors.right: parent.right
                text: scope.zone === "" ? "Time zone unavailable" : "Time zone: " + scope.zone
                color: Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Text {
                id: ntp

                anchors.top: zone.bottom
                anchors.topMargin: 6
                anchors.left: parent.left
                anchors.right: parent.right
                text: !scope.known ? "Internet time unavailable" : scope.sync ? "Internet time is on" : "Internet time is off"
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Text {
                anchors.top: ntp.bottom
                anchors.topMargin: 6
                anchors.left: parent.left
                anchors.right: parent.right
                text: Qt.formatDate(now.date, "dddd, MMMM d, yyyy")
                color: "#3d5a86"
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Math.max(10, Luna.text - 1)
            }

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: buttons.top
                anchors.bottomMargin: 6
                visible: scope.problem !== ""
                text: scope.problem
                color: "#7a1a1a"
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Row {
                id: buttons

                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: 8

                LunaButton {
                    label: "Time and Language"
                    onClicked: Panels.settings("time")
                }

                LunaButton {
                    enabled: scope.known && !clock.running
                    label: scope.sync ? "Turn internet time off" : "Turn internet time on"
                    onClicked: scope.apply(scope.sync ? "off" : "on")
                }

                LunaButton {
                    label: "Close"
                    onClicked: Panels.close()
                }
            }
        }
    }
}
