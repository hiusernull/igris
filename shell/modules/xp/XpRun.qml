import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services
import "../../lib/xp.js" as Xp

Overlay {
    name: "run"
    when: Theme.style === "xp"

    content: FocusScope {
        id: scope

        readonly property var pal: Xp.palette(Theme.mode, Settings.contrast, Theme.c)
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
                    scope.error = problem.text.trim() || "Windows cannot find the specified file or command.";
                }
            }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            anchors.top: Theme.bottom ? undefined : parent.top
            anchors.margins: 10
            width: Math.min(parent.width - 20, 412)
            height: titleBar.height + contentCol.implicitHeight + 28
            topLeftRadius: 8
            topRightRadius: 8
            color: scope.pal.dialogBg
            border.width: 2
            border.color: scope.pal.headerLow
            clip: true

            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                id: titleBar

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 30
                topLeftRadius: 6
                topRightRadius: 6
                gradient: Gradient {
                    GradientStop { position: 0.0; color: scope.pal.headerTop }
                    GradientStop { position: 0.45; color: scope.pal.headerMid }
                    GradientStop { position: 1.0; color: scope.pal.headerLow }
                }

                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Run"
                    color: scope.pal.headerText
                    font.family: Theme.font.sans
                    font.pixelSize: Math.round(13 * Theme.font.zoom)
                    font.bold: true
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20
                    radius: 3
                    color: closeHit.containsMouse ? "#ee5b41" : "#d84327"
                    border.width: 1
                    border.color: "#ffffff"

                    Text {
                        anchors.centerIn: parent
                        text: "×"
                        color: "#ffffff"
                        font.pixelSize: 13
                        font.bold: true
                    }

                    MouseArea {
                        id: closeHit

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Panels.close()
                    }
                }
            }

            Column {
                id: contentCol

                anchors.top: titleBar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 14
                spacing: 12

                Row {
                    width: parent.width
                    spacing: 12

                    Rectangle {
                        width: 34
                        height: 34
                        radius: 4
                        color: scope.pal.selectBg

                        Icon {
                            anchors.centerIn: parent
                            name: "open_in_new"
                            size: 20
                            color: "#ffffff"
                        }
                    }

                    Text {
                        width: parent.width - 46
                        wrapMode: Text.WordWrap
                        text: "Type the name of a program, folder, document, or Internet resource, and Igris will open it for you."
                        color: scope.pal.dialogText
                        font.family: Theme.font.sans
                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                    }
                }

                Row {
                    width: parent.width
                    spacing: 10

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Open:"
                        color: scope.pal.dialogText
                        font.family: Theme.font.sans
                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                    }

                    Rectangle {
                        width: parent.width - x
                        height: 26
                        radius: 2
                        color: scope.pal.inputBg
                        border.width: 1
                        border.color: field.activeFocus ? scope.pal.selectBg : scope.pal.inputBorder

                        TextInput {
                            id: field

                            anchors.left: parent.left
                            anchors.right: dropBtn.left
                            anchors.leftMargin: 6
                            anchors.rightMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            focus: true
                            clip: true
                            text: Settings.runHistory.length > 0 ? Settings.runHistory[0] : ""
                            color: scope.pal.dialogText
                            font.family: Theme.font.sans
                            font.pixelSize: Math.round(12 * Theme.font.zoom)
                            Component.onCompleted: selectAll()
                            Keys.onReturnPressed: scope.go()
                            Keys.onEnterPressed: scope.go()
                            Keys.onDownPressed: if (Settings.runHistory.length > 0)
                                scope.listing = true
                            onTextChanged: scope.error = ""
                        }

                        Rectangle {
                            id: dropBtn

                            visible: Settings.runHistory.length > 0
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            anchors.margins: 1
                            width: 20
                            color: dropHit.containsMouse ? scope.pal.rightBg : scope.pal.buttonLow
                            border.width: 1
                            border.color: scope.pal.inputBorder

                            Text {
                                anchors.centerIn: parent
                                text: "▾"
                                color: scope.pal.buttonText
                                font.pixelSize: 10
                            }

                            MouseArea {
                                id: dropHit

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: scope.listing = !scope.listing
                            }
                        }
                    }
                }

                Rectangle {
                    visible: scope.listing && Settings.runHistory.length > 0
                    width: parent.width - 44
                    x: 44
                    height: Math.min(120, histCol.implicitHeight + 4)
                    color: scope.pal.inputBg
                    border.width: 1
                    border.color: scope.pal.inputBorder
                    clip: true

                    Flickable {
                        anchors.fill: parent
                        anchors.margins: 2
                        contentHeight: histCol.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: histCol

                            width: parent.width

                            Repeater {
                                model: Settings.runHistory

                                Rectangle {
                                    id: histRow

                                    required property string modelData

                                    width: parent.width
                                    height: 22
                                    color: histHit.containsMouse ? scope.pal.selectBg : "transparent"

                                    Text {
                                        x: 6
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 12
                                        text: histRow.modelData
                                        elide: Text.ElideRight
                                        color: histHit.containsMouse ? scope.pal.selectText : scope.pal.dialogText
                                        font.family: Theme.font.sans
                                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                                    }

                                    MouseArea {
                                        id: histHit

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            field.text = histRow.modelData;
                                            scope.listing = false;
                                            field.forceActiveFocus();
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                Text {
                    visible: scope.error !== ""
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: scope.error
                    color: "#c42b1c"
                    font.family: Theme.font.sans
                    font.pixelSize: Math.round(11 * Theme.font.zoom)
                }

                Row {
                    anchors.right: parent.right
                    spacing: 8

                    Repeater {
                        model: [
                            { label: "OK", primary: true, run: () => scope.go() },
                            { label: "Cancel", primary: false, run: () => Panels.close() },
                            {
                                label: "Browse...",
                                primary: false,
                                run: () => {
                                    Panels.close();
                                    Quickshell.execDetached(["igris", "reveal", Places.home]);
                                }
                            }
                        ]

                        Rectangle {
                            id: actionBtn

                            required property var modelData

                            width: 78
                            height: 25
                            radius: 3
                            border.width: modelData.primary ? 2 : 1
                            border.color: modelData.primary ? scope.pal.selectBg : scope.pal.buttonBorder
                            gradient: Gradient {
                                GradientStop { position: 0.0; color: btnArea.pressed ? scope.pal.buttonLow : scope.pal.buttonTop }
                                GradientStop { position: 1.0; color: scope.pal.buttonLow }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: actionBtn.modelData.label
                                color: scope.pal.buttonText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                            }

                            MouseArea {
                                id: btnArea

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: actionBtn.modelData.run()
                            }
                        }
                    }
                }
            }
        }
    }
}
