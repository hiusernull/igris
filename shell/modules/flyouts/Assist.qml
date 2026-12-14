import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Scope {
    id: root

    property string side: "left"
    readonly property string free: side === "left" ? "right" : "left"

    IpcHandler {
        target: "snap"

        function assist(side: string): void {
            if (!Settings.snapAssist)
                return;
            root.side = side;
            Windows.refresh();
            if (Panels.open !== "assist")
                Panels.toggle("assist");
        }
    }

    Overlay {
        name: "assist"
        when: Theme.fluent

        content: FocusScope {
            id: scope

            readonly property var choices: Windows.list.filter(w => w.workspace === (I3.focusedWorkspace?.name ?? "") && !w.focused && !w.minimized)
            property int index: 0

            function pick(window) {
                Panels.close();
                Quickshell.execDetached(["igris", "snap", root.free, String(window.id)]);
            }

            focus: true
            Keys.onEscapePressed: Panels.close()
            Keys.onLeftPressed: index = Math.max(0, index - 1)
            Keys.onRightPressed: index = Math.min(choices.length - 1, index + 1)
            Keys.onReturnPressed: if (choices[index])
                pick(choices[index])

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.close()
            }

            Rectangle {
                x: root.free === "right" ? parent.width / 2 + 6 : 6
                y: 6
                width: parent.width / 2 - 12
                height: parent.height - Theme.size.bar - 12
                radius: Theme.size.overlay
                color: Theme.alpha(Theme.c.surface, 0.55)
                border.width: 1
                border.color: Theme.stroke

                MouseArea {
                    anchors.fill: parent
                }

                Flow {
                    anchors.centerIn: parent
                    width: Math.min(parent.width - 48, 3 * 236)
                    spacing: 12

                    Repeater {
                        model: scope.choices

                        Rectangle {
                            id: card

                            required property var modelData
                            required property int index
                            readonly property var entry: Windows.entry(modelData)

                            width: 224
                            height: 150
                            radius: Theme.size.radius
                            color: scope.index === index || hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.12) : Theme.alpha(Theme.c.surfaceContainerHigh, 0.9)
                            border.width: scope.index === index ? 2 : 1
                            border.color: scope.index === index ? Theme.c.primary : Theme.stroke

                            Row {
                                x: 12
                                y: 10
                                width: parent.width - 24
                                spacing: 8

                                IconImage {
                                    implicitSize: 16
                                    source: Quickshell.iconPath(card.entry?.icon ?? card.modelData.app, "application-x-executable")
                                }

                                Label {
                                    width: parent.width - 24
                                    elide: Text.ElideRight
                                    text: card.modelData.title || card.entry?.name || card.modelData.app
                                    font.pixelSize: Theme.font.small + 1
                                }
                            }

                            IconImage {
                                anchors.centerIn: parent
                                anchors.verticalCenterOffset: 12
                                implicitSize: 56
                                asynchronous: true
                                source: Quickshell.iconPath(card.entry?.icon ?? card.modelData.app, "application-x-executable")
                            }

                            MouseArea {
                                id: hit

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: scope.pick(card.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
