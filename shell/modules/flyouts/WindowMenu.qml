import QtQuick
import Quickshell
import Quickshell.I3
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "winmenu"
    when: Theme.fluent

    content: FocusScope {
        id: scope

        readonly property var window: Windows.list.find(w => w.focused) ?? null
        readonly property var screen: Quickshell.screens.find(s => s.name === window?.output) ?? null
        readonly property var choices: [["restore", "Restore", window?.floating ?? false], ["minimize", "Minimize", true], ["open_in_full", "Resize", true], ["crop_square", "Maximize", true], ["close", "Close", true]]
        property int index: 0

        function apply(what) {
            const id = window?.id;
            Panels.close();
            if (id === undefined)
                return;
            if (what === "Restore")
                I3.dispatch(`[con_id=${id}] floating disable`);
            else if (what === "Minimize")
                Windows.minimize(id);
            else if (what === "Resize")
                Windows.control("resize", id);
            else if (what === "Maximize")
                Windows.control("maximize", id);
            else if (what === "Close")
                I3.dispatch(`[con_id=${id}] kill`);
        }

        focus: true
        Component.onCompleted: Windows.refresh()
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: index = Math.max(0, index - 1)
        Keys.onDownPressed: index = Math.min(choices.length - 1, index + 1)
        Keys.onReturnPressed: if (choices[index][2])
            apply(choices[index][1])
        Keys.onPressed: event => {
            const keys = {
                [Qt.Key_R]: "Restore",
                [Qt.Key_N]: "Minimize",
                [Qt.Key_S]: "Resize",
                [Qt.Key_X]: "Maximize",
                [Qt.Key_C]: "Close"
            };
            if (keys[event.key]) {
                apply(keys[event.key]);
                event.accepted = true;
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: Panels.close()
        }

        Panel {
            x: Math.max(8, Math.min(parent.width - width - 8, (scope.window?.x ?? 0) - (scope.screen?.x ?? 0) + 8))
            y: Math.max(8, Math.min(parent.height - height - 8, (scope.window?.y ?? 0) - (scope.screen?.y ?? 0) + 8))
            width: 220
            height: list.implicitHeight + 8

            Column {
                id: list

                x: 4
                y: 4
                width: parent.width - 8

                Repeater {
                    model: scope.choices

                    Rectangle {
                        id: row

                        required property var modelData
                        required property int index

                        width: parent.width
                        height: 34
                        radius: Theme.size.control
                        opacity: modelData[2] ? 1 : 0.45
                        color: (hit.containsMouse || scope.index === index) && modelData[2] ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                        Icon {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            name: row.modelData[0]
                            size: 16
                        }

                        Label {
                            x: 38
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData[1]
                        }

                        Label {
                            visible: row.modelData[1] === "Close"
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Alt+F4"
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }

                        MouseArea {
                            id: hit

                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: row.modelData[2]
                            onEntered: scope.index = row.index
                            onClicked: scope.apply(row.modelData[1])
                        }
                    }
                }
            }
        }
    }
}
