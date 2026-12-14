import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "session"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property int index: 1
        property string armed: ""
        property string problem: ""
        readonly property var actions: [
            { name: "Stand By", intent: "standby" },
            { name: "Turn Off", intent: "turnoff" },
            { name: "Restart", intent: "restart" }
        ]

        function commandFor(intent) {
            if (intent === "standby")
                return ["systemctl", "suspend"];
            if (intent === "turnoff")
                return ["systemctl", "poweroff"];
            return ["systemctl", "reboot"];
        }

        function choose(at) {
            const action = actions[at];
            if (!action || power.running)
                return;
            index = at;
            if (armed !== action.intent) {
                armed = action.intent;
                disarm.restart();
                problem = "";
                return;
            }
            if (action.intent === "standby")
                Panels.locked = true;
            armed = "";
            disarm.stop();
            power.command = commandFor(action.intent);
            power.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        onIndexChanged: armed = ""

        Timer {
            id: disarm
            interval: 4500
            onTriggered: scope.armed = ""
        }

        Connections {
            target: Panels
            function onOpenChanged() {
                scope.armed = "";
                scope.problem = "";
                disarm.stop();
            }
        }
        Keys.onEscapePressed: Panels.close()
        Keys.onLeftPressed: {
            armed = "";
            index = (index + actions.length - 1) % actions.length;
        }
        Keys.onRightPressed: {
            armed = "";
            index = (index + 1) % actions.length;
        }
        Keys.onUpPressed: {
            armed = "";
            index = (index + actions.length - 1) % actions.length;
        }
        Keys.onDownPressed: {
            armed = "";
            index = (index + 1) % actions.length;
        }
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) choose(index); }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) choose(index); }

        Process {
            id: power

            onExited: code => {
                if (code === 0)
                    Panels.close();
                else
                    scope.problem = "That action could not be completed";
            }
        }

        Rectangle {
            id: dialog

            anchors.centerIn: parent
            width: Math.min(326, parent.width)
            height: 208
            color: "#003399"
            border.color: "#001551"

            Text {
                x: 10
                y: 10
                text: "Turn off computer"
                color: "white"
                font.family: Luna.face
                font.pixelSize: Luna.text + 6
                font.bold: true
            }

            Image {
                x: parent.width - 43
                y: 5
                width: 32
                height: 32
                source: "flag.svg"
            }

            Rectangle {
                x: 1
                y: 43
                width: parent.width - 2
                height: 121
                gradient: Gradient {
                    GradientStop { position: 0; color: "#86a8ed" }
                    GradientStop { position: 0.03; color: "#597ede" }
                    GradientStop { position: 0.5; color: "#7b9feb" }
                    GradientStop { position: 0.98; color: "#597ede" }
                    GradientStop { position: 1; color: "#f1b158" }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 24

                    Repeater {
                        model: scope.actions

                        Item {
                            id: choice

                            required property var modelData
                            required property int index
                            width: 89
                            height: 68

                            LunaSymbol {
                                anchors.horizontalCenter: parent.horizontalCenter
                                action: choice.modelData.intent
                                opacity: scope.index === choice.index ? 1 : 0.87
                            }

                            Text {
                                y: 45
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: choice.modelData.name
                                color: "white"
                                font.family: Luna.face
                                font.pixelSize: Luna.text
                                font.bold: true
                                font.underline: scope.index === choice.index
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onPositionChanged: scope.index = choice.index
                                onClicked: scope.choose(choice.index)
                            }
                        }
                    }
                }

                Text {
                    width: parent.width - 8
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 7
                    horizontalAlignment: Text.AlignHCenter
                    color: "white"
                    text: scope.problem || (scope.armed ? "Choose " + scope.actions[scope.index].name + " again to confirm." : "")
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }
            }

            LunaButton {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 10
                label: "Cancel"
                onClicked: Panels.close()
            }
        }
    }
}
