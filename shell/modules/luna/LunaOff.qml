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

        property int index: 0
        property string armed: ""
        property string problem: ""
        readonly property var actions: [
            { name: "Stand By", intent: "standby", confirm: false },
            { name: "Turn Off", intent: "turnoff", confirm: true },
            { name: "Restart", intent: "restart", confirm: true },
            { name: "Log Off", intent: "logoff", confirm: true }
        ]

        function commandFor(intent) {
            if (intent === "standby")
                return ["systemctl", "suspend"];
            if (intent === "turnoff")
                return ["systemctl", "poweroff"];
            if (intent === "restart")
                return ["systemctl", "reboot"];
            return ["swaymsg", "exit"];
        }

        function choose(at) {
            const action = actions[at];
            if (!action || power.running)
                return;
            index = at;
            if (action.confirm && armed !== action.intent) {
                armed = action.intent;
                problem = "";
                return;
            }
            if (action.intent === "standby")
                Panels.locked = true;
            power.command = commandFor(action.intent);
            power.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: {
            const at = actions.findIndex(action => action.intent === Luna.intent);
            index = at < 0 ? 1 : at;
            forceActiveFocus();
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
        Keys.onReturnPressed: choose(index)
        Keys.onEnterPressed: choose(index)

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
            width: Math.min(440, parent.width)
            height: 250
            color: "#ece9d8"
            border.width: 3
            border.color: Luna.blueEdge

            Rectangle {
                id: caption

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 28
                gradient: Gradient {
                    GradientStop { position: 0; color: Luna.blueTop }
                    GradientStop { position: 1; color: Luna.blueBottom }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Turn off computer"
                    color: "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    font.bold: true
                }
            }

            Row {
                anchors.top: caption.bottom
                anchors.topMargin: 18
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 12

                Repeater {
                    model: scope.actions.slice(0, 3)

                    Rectangle {
                        id: choice

                        required property var modelData
                        required property int index
                        readonly property bool chosen: scope.index === index
                        width: 112
                        height: 92
                        radius: 4
                        color: chosen ? "#d7e4f8" : "#f7f4ea"
                        border.width: chosen ? 2 : 1
                        border.color: chosen ? Luna.highlight : "#8d8a7b"

                        Rectangle {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.top: parent.top
                            anchors.topMargin: 14
                            width: 28
                            height: 28
                            radius: 14
                            color: "transparent"
                            border.width: 3
                            border.color: Luna.ink

                            Rectangle {
                                visible: choice.modelData.intent === "standby"
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.top: parent.top
                                width: 3
                                height: 10
                                color: Luna.ink
                            }

                            Rectangle {
                                visible: choice.modelData.intent === "turnoff"
                                anchors.centerIn: parent
                                width: 8
                                height: 8
                                radius: 4
                                color: Luna.ink
                            }

                            Text {
                                visible: choice.modelData.intent === "restart"
                                anchors.centerIn: parent
                                text: "R"
                                color: Luna.ink
                                font.family: Luna.face
                                font.pixelSize: 12
                                font.bold: true
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 10
                            text: choice.modelData.name
                            color: Luna.ink
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                            font.bold: choice.chosen
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: scope.choose(choice.index)
                        }

                        Accessible.role: Accessible.Button
                        Accessible.name: choice.modelData.name
                        Accessible.onPressAction: scope.choose(choice.index)
                    }
                }
            }

            Rectangle {
                id: logoff

                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: note.top
                anchors.bottomMargin: 8
                width: 160
                height: 28
                radius: 3
                color: scope.index === 3 ? "#d7e4f8" : "#f7f4ea"
                border.width: scope.index === 3 ? 2 : 1
                border.color: scope.index === 3 ? Luna.highlight : "#8d8a7b"

                Text {
                    anchors.centerIn: parent
                    text: scope.armed === "logoff" ? "Log Off again" : "Log Off"
                    color: Luna.ink
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    font.bold: scope.index === 3
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: scope.choose(3)
                }
            }

            Text {
                id: note

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 8
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: scope.problem !== "" ? scope.problem : scope.armed !== "" ? "Choose " + scope.actions[scope.index].name + " again to confirm" : "Stand by, turn off, restart or log off"
                color: scope.problem !== "" ? "#8a1f11" : Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
            }
        }
    }
}
