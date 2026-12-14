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
        readonly property var aliases: ({
                "winver": () => Panels.settings("about"),
                "desk.cpl": () => Panels.settings("personalization"),
                "timedate.cpl": () => Panels.settings("time"),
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
            const text = commandField.text.trim();
            if (text === "" || launch.running)
                return;
            error = "";
            const alias = aliases[text.toLowerCase()];
            if (Object.prototype.hasOwnProperty.call(aliases, text.toLowerCase())) {
                remember(text);
                Panels.close();
                alias();
                return;
            }
            launch.command = ["igris", "open", text];
            launch.running = true;
        }

        focus: true
        Keys.onEscapePressed: history.expanded ? history.expanded = false : Panels.close()

        RunChooser {
            id: chooser
            field: commandField
        }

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
            visible: !chooser.visible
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
                            height: commandField.activeFocus ? 2 : 1
                            color: commandField.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
                        }

                        TextInput {
                            id: commandField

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
                            onTextEdited: history.expanded = false
                            Keys.onReturnPressed: event => { if (!event.isAutoRepeat) scope.go(); }
                            Keys.onEnterPressed: event => { if (!event.isAutoRepeat) scope.go(); }
                            Keys.onDownPressed: history.move(1)
                            Keys.onUpPressed: history.move(-1)
                        }

                        Button {
                            id: drop

                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            icon: "keyboard_arrow_down"
                            iconSize: 14
                            implicitWidth: 28
                            implicitHeight: 28
                            enabled: history.count > 0
                            opacity: enabled ? 1 : 0.5
                            onClicked: {
                                history.expanded = !history.expanded;
                                commandField.forceActiveFocus();
                            }
                        }
                    }
                }

                RunHistory {
                    id: history
                    width: parent.width
                    field: commandField
                }

                Label {
                    visible: scope.error !== ""
                    width: parent.width
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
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
                        enabled: !!commandField.text.trim() && !launch.running
                        opacity: enabled ? 1 : 0.5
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
                            history.expanded = false;
                            chooser.open();
                        }
                    }
                }
            }
        }
    }
}
