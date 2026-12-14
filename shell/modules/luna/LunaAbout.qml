import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunaabout"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property var info: ({})
        property string problem: ""
        readonly property var rows: [
            { key: "name", label: "Computer" },
            { key: "model", label: "Model" },
            { key: "os", label: "System" },
            { key: "kernel", label: "Kernel" },
            { key: "processor", label: "Processor" },
            { key: "threads", label: "Processors" },
            { key: "memory", label: "Memory" },
            { key: "sway", label: "Windowing" }
        ]

        function value(key) {
            const raw = info[key];
            if (raw === undefined || raw === null || raw === "")
                return "—";
            if (key === "memory") {
                const bytes = Number(raw);
                if (!Number.isFinite(bytes) || bytes <= 0)
                    return "—";
                return (Math.round(bytes / 1024 / 1024 / 102.4) / 10) + " GB";
            }
            return String(raw);
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()

        Process {
            command: ["igris", "about"]
            running: true
            stdout: StdioCollector {
                id: out
            }
            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code !== 0) {
                    scope.problem = errors.text.trim() || "System information could not be read";
                    return;
                }
                try {
                    scope.info = JSON.parse(out.text);
                    scope.problem = "";
                } catch (e) {
                    scope.problem = "System information could not be read";
                }
            }
        }

        LunaBox {
            title: "System Properties"
            boxWidth: 500
            boxHeight: 360

            Column {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                spacing: 4

                Repeater {
                    model: scope.rows

                    Row {
                        required property var modelData
                        width: parent.width
                        spacing: 8

                        Text {
                            width: 110
                            text: modelData.label
                            color: "#3d5a86"
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                        }

                        Text {
                            width: parent.width - 118
                            text: scope.value(modelData.key)
                            color: Luna.ink
                            elide: Text.ElideRight
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                        }
                    }
                }
            }

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: close.top
                anchors.bottomMargin: 8
                visible: scope.problem !== ""
                text: scope.problem
                color: "#7a1a1a"
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            LunaButton {
                id: close

                anchors.right: parent.right
                anchors.bottom: parent.bottom
                label: "OK"
                onClicked: Panels.close()
            }
        }
    }
}
