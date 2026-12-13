import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "project"
    when: Theme.fluent

    content: FocusScope {
        id: scope

        readonly property var active: Displays.list.filter(o => o.active)
        readonly property string mode: Displays.list.length < 2 ? "pc" : active.length > 1 ? "extend" : active[0] && /^(eDP|LVDS|DSI)/.test(active[0].name) ? "pc" : "second"
        property int index: Math.max(0, ["pc", "duplicate", "extend", "second"].indexOf(mode))

        function apply(choice) {
            Panels.close();
            if (choice !== "duplicate")
                Quickshell.execDetached(["igris", "outputs", "project", choice]);
        }

        focus: true
        Component.onCompleted: Displays.refresh()
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: index = Math.max(0, index - 1)
        Keys.onDownPressed: index = Math.min(3, index + 1)
        Keys.onReturnPressed: apply(["pc", "duplicate", "extend", "second"][index])

        Panel {
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 12
            width: 360
            height: column.implicitHeight + 32

            Column {
                id: column

                x: 16
                y: 16
                width: parent.width - 32
                spacing: 8

                Label {
                    text: "Project"
                    font.pixelSize: Theme.font.title + 2
                    font.weight: Font.DemiBold
                    bottomPadding: 4
                }

                Label {
                    visible: Displays.list.length < 2
                    width: parent.width
                    wrapMode: Text.WordWrap
                    text: "Connect another display to choose how to project."
                    color: Theme.c.onSurfaceVariant
                }

                Repeater {
                    model: [["pc", "PC screen only", "laptop"], ["duplicate", "Duplicate", "content_copy"], ["extend", "Extend", "splitscreen"], ["second", "Second screen only", "desktop_windows"]]

                    Rectangle {
                        id: tile

                        required property var modelData
                        required property int index
                        readonly property bool usable: Displays.list.length > 1 && modelData[0] !== "duplicate"

                        width: column.width
                        height: 64
                        radius: Theme.size.radius
                        opacity: usable ? 1 : 0.45
                        color: scope.mode === modelData[0] ? Theme.alpha(Theme.c.primary, 0.18) : scope.index === index || hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : Theme.alpha(Theme.c.onSurface, 0.04)
                        border.width: scope.index === index ? 2 : 1
                        border.color: scope.index === index ? Theme.c.primary : Theme.stroke

                        Icon {
                            id: art

                            x: 18
                            anchors.verticalCenter: parent.verticalCenter
                            name: tile.modelData[2]
                            size: 28
                        }

                        Column {
                            anchors.left: art.right
                            anchors.leftMargin: 16
                            anchors.verticalCenter: parent.verticalCenter

                            Label {
                                text: tile.modelData[1]
                            }

                            Label {
                                visible: tile.modelData[0] === "duplicate"
                                text: "Not available on sway"
                                color: Theme.c.onSurfaceVariant
                                font.pixelSize: Theme.font.small
                            }
                        }

                        MouseArea {
                            id: hit

                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: tile.usable
                            onClicked: scope.apply(tile.modelData[0])
                        }
                    }
                }

                Entry {
                    width: column.width
                    implicitHeight: 36
                    icon: "settings"
                    title: "Display settings"
                    onClicked: {
                        Panels.close();
                        Panels.settings("display");
                    }
                }
            }
        }
    }
}
