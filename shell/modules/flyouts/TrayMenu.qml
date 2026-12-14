import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "traymenu"
    when: Theme.fluent

    content: FocusScope {
        id: scope

        property var stack: [Panels.target?.menu ?? null]
        readonly property var menu: stack[stack.length - 1]

        focus: true
        Keys.onEscapePressed: stack.length > 1 ? stack = stack.slice(0, -1) : Panels.close()

        QsMenuOpener {
            id: opener

            menu: scope.menu
        }

        Panel {
            x: Math.max(0, Math.min(parent.width - width, Panels.at - width / 2))
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: 260
            height: list.implicitHeight + 8

            Column {
                id: list

                x: 4
                y: 4
                width: parent.width - 8

                Rectangle {
                    visible: scope.stack.length > 1
                    width: parent.width
                    height: 34
                    radius: Theme.size.control
                    color: back.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                    Icon {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevron_left"
                        size: 16
                    }

                    Label {
                        x: 36
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Back"
                    }

                    MouseArea {
                        id: back

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: scope.stack = scope.stack.slice(0, -1)
                    }
                }

                Repeater {
                    model: opener.children

                    Item {
                        id: row

                        required property QsMenuEntry modelData

                        width: list.width
                        height: modelData.isSeparator ? 9 : 34

                        Rectangle {
                            visible: row.modelData.isSeparator
                            anchors.centerIn: parent
                            width: parent.width - 8
                            height: 1
                            color: Theme.stroke
                        }

                        Rectangle {
                            visible: !row.modelData.isSeparator
                            anchors.fill: parent
                            radius: Theme.size.control
                            opacity: row.modelData.enabled ? 1 : 0.45
                            color: hit.containsMouse && row.modelData.enabled ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                            Icon {
                                visible: row.modelData.buttonType !== QsMenuButtonType.None && row.modelData.checkState === Qt.Checked
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                name: row.modelData.buttonType === QsMenuButtonType.RadioButton ? "circle" : "check"
                                size: 14
                                fill: 1
                            }

                            IconImage {
                                visible: row.modelData.icon !== "" && row.modelData.buttonType === QsMenuButtonType.None
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                implicitSize: 16
                                source: row.modelData.icon
                                asynchronous: true
                            }

                            Label {
                                x: 36
                                width: parent.width - 64
                                anchors.verticalCenter: parent.verticalCenter
                                text: row.modelData.text.replace(/_([^_])/g, "$1")
                                elide: Text.ElideRight
                            }

                            Icon {
                                visible: row.modelData.hasChildren
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                name: "chevron_right"
                                size: 14
                            }

                            MouseArea {
                                id: hit

                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: row.modelData.enabled
                                onClicked: {
                                    if (row.modelData.hasChildren) {
                                        scope.stack = scope.stack.concat([row.modelData]);
                                        return;
                                    }
                                    row.modelData.triggered();
                                    Panels.close();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
