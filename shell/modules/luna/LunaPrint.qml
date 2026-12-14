import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunaprint"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property var printers: []
        property int index: 0
        property string problem: ""
        property string confirm: ""
        readonly property var current: printers[index] || null

        function reload() {
            list.command = ["igris", "printers"];
            list.running = true;
        }

        function act(kind) {
            const printer = current;
            if (!printer || job.running)
                return;
            if (kind === "cancel" && confirm !== printer.name) {
                confirm = printer.name;
                problem = "Choose Cancel jobs again to cancel all jobs for " + printer.name + ".";
                return;
            }
            confirm = "";
            job.command = ["igris", "printers", kind, printer.name];
            job.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: {
            reload();
            forceActiveFocus();
        }
        onPrintersChanged: if (index >= printers.length)
            index = 0
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: if (printers.length > 0)
            index = (index + printers.length - 1) % printers.length
        Keys.onDownPressed: if (printers.length > 0)
            index = (index + 1) % printers.length

        Process {
            id: list

            stdout: StdioCollector {
                id: out
            }
            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code !== 0) {
                    scope.printers = [];
                    scope.problem = errors.text.trim() || "Printers could not be listed";
                    return;
                }
                try {
                    const text = out.text.trim();
                    let rows = [];
                    if (text.startsWith("["))
                        rows = JSON.parse(text);
                    else if (text.startsWith("{"))
                        rows = text.split("\n").filter(line => line.trim()).map(line => JSON.parse(line));
                    scope.printers = Array.isArray(rows) ? rows.filter(row => row && row.name) : [];
                    scope.problem = "";
                } catch (e) {
                    scope.printers = [];
                    scope.problem = "Printers could not be listed";
                }
            }
        }

        Process {
            id: job

            stderr: StdioCollector {
                id: jobErrors
            }
            onExited: code => {
                if (code !== 0)
                    scope.problem = jobErrors.text.trim() || "That printer action could not be completed";
                else if (command[2] === "add")
                    Panels.close();
                else
                    scope.reload();
            }
        }

        LunaBox {
            title: "Printers and Faxes"
            boxWidth: 480
            boxHeight: 320

            LunaButton {
                id: add
                anchors.right: parent.right
                anchors.top: parent.top
                label: "Add a printer"
                enabled: !job.running && !list.running
                onClicked: {
                    scope.confirm = "";
                    job.command = ["igris", "printers", "add"];
                    job.running = true;
                }
            }

            Text {
                id: status

                anchors.left: parent.left
                anchors.right: add.left
                anchors.rightMargin: 6
                anchors.verticalCenter: add.verticalCenter
                text: scope.problem !== "" ? scope.problem : scope.printers.length === 0 ? "No printers are installed" : scope.printers.length + " printer" + (scope.printers.length === 1 ? "" : "s")
                color: scope.problem !== "" ? "#7a1a1a" : Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                id: view

                anchors.top: add.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: buttons.top
                anchors.bottomMargin: 8
                clip: true
                model: scope.printers
                currentIndex: scope.index
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index
                    width: view.width
                    height: 32
                    radius: 2
                    color: scope.index === index ? Luna.highlight : "transparent"

                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.46
                        text: (row.modelData.default ? "* " : "") + row.modelData.name
                        color: scope.index === row.index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.state + (row.modelData.jobs > 0 ? "  " + row.modelData.jobs : "")
                        color: scope.index === row.index ? "#ffffff" : "#3d5a86"
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: scope.index = row.index
                    }
                }
            }

            Row {
                id: buttons

                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: 8

                LunaButton {
                    label: "Default"
                    enabled: !job.running && scope.current !== null && !scope.current.default
                    onClicked: scope.act("default")
                }

                LunaButton {
                    label: "Test page"
                    enabled: !job.running && scope.current !== null
                    onClicked: scope.act("test")
                }

                LunaButton {
                    label: "Cancel jobs"
                    enabled: !job.running && scope.current !== null && scope.current.jobs > 0
                    onClicked: scope.act("cancel")
                }

                LunaButton {
                    label: "Close"
                    onClicked: Panels.close()
                }
            }
        }
    }
}
