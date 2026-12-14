import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "run"
    when: Theme.fluent

    content: FocusScope {
        id: scope

        property string error: ""
        property bool listing: false
        readonly property var aliases: ({
                "control": () => Panels.settings("home"),
                "ms-settings:": () => Panels.settings("home"),
                "taskmgr": () => Panels.toggle("taskmgr"),
                "explorer": () => Places.open("explorer"),
                "cmd": () => Quickshell.execDetached(["igris", "open", "foot"]),
                "powershell": () => Quickshell.execDetached(["igris", "open", "foot"]),
                "wt": () => Quickshell.execDetached(["igris", "open", "foot"])
            })

        function remember(text) {
            Settings.runHistory = [text].concat(Settings.runHistory.filter(t => t !== text)).slice(0, 12);
        }

        function go() {
            const text = field.text.trim();
            if (text === "" || launch.running)
                return;
            error = "";
            const alias = aliases[text.toLowerCase()];
            if (alias) {
                remember(text);
                Panels.close();
                alias();
                return;
            }
            launch.command = ["igris", "open", text];
            launch.running = true;
        }

        focus: true
        Keys.onEscapePressed: listing ? listing = false : Panels.close()

        Process {
            id: launch

            stderr: StdioCollector {
                id: problem
            }
            onExited: code => {
                if (code === 0) {
                    scope.remember(launch.command[2]);
                    Panels.close();
                } else {
                    scope.error = problem.text.trim() || "Could not open it";
                }
            }
        }

        Panel {
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.margins: 12
            width: 420
            height: column.implicitHeight + 32

            Column {
                id: column

                x: 18
                y: 16
                width: parent.width - 36
                spacing: 12

                Row {
                    spacing: 10

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "open_in_new"
                        size: 18
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Run"
                        font.weight: Font.DemiBold
                    }
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: "Type the name of a program, folder, document, or Internet resource, and it will open for you."
                    color: Theme.c.onSurfaceVariant
                }

                Row {
                    width: parent.width
                    spacing: 10

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Open:"
                    }

                    Rectangle {
                        id: box

                        width: parent.width - x
                        height: 32
                        radius: Theme.size.control
                        color: Theme.alpha(Theme.c.onSurface, 0.05)
                        border.width: 1
                        border.color: scope.error ? Theme.c.error : Theme.stroke

                        Rectangle {
                            anchors.bottom: parent.bottom
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: parent.width - 2
                            height: field.activeFocus ? 2 : 1
                            color: field.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
                        }

                        TextInput {
                            id: field

                            anchors.left: parent.left
                            anchors.right: drop.left
                            anchors.leftMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            focus: true
                            clip: true
                            text: Settings.runHistory[0] ?? ""
                            color: Theme.c.onSurface
                            selectionColor: Theme.c.primary
                            selectedTextColor: Theme.c.onPrimary
                            font.family: Theme.font.sans
                            font.pixelSize: Theme.font.body
                            Component.onCompleted: selectAll()
                            onTextChanged: scope.error = ""
                            Keys.onReturnPressed: scope.go()
                            Keys.onDownPressed: scope.listing = Settings.runHistory.length > 0
                        }

                        Button {
                            id: drop

                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            icon: "keyboard_arrow_down"
                            iconSize: 14
                            implicitWidth: 28
                            implicitHeight: 28
                            onClicked: scope.listing = !scope.listing && Settings.runHistory.length > 0
                        }
                    }
                }

                Column {
                    visible: scope.listing
                    width: parent.width

                    Repeater {
                        model: scope.listing ? Settings.runHistory : []

                        Entry {
                            required property string modelData

                            width: parent.width
                            implicitHeight: 32
                            title: modelData
                            onClicked: {
                                field.text = modelData;
                                scope.listing = false;
                                field.forceActiveFocus();
                            }
                        }
                    }
                }

                Label {
                    visible: scope.error !== ""
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: scope.error
                    color: Theme.c.error
                }

                Row {
                    anchors.right: parent.right
                    spacing: 8

                    Button {
                        width: 96
                        text: "OK"
                        active: true
                        onClicked: scope.go()
                    }

                    Button {
                        width: 96
                        text: "Cancel"
                        onClicked: Panels.close()
                    }

                    Button {
                        width: 96
                        text: "Browse…"
                        onClicked: {
                            Panels.close();
                            Places.open("explorer");
                        }
                    }
                }
            }
        }
    }
}
