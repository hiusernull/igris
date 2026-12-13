import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "snap"

    content: FocusScope {
        focus: true

        Panel {
            readonly property var layouts: [
                [[0, 0, 0.5, 1], [0.5, 0, 0.5, 1]],
                [[0, 0, 0.66, 1], [0.66, 0, 0.34, 1]],
                [[0, 0, 0.33, 1], [0.33, 0, 0.34, 1], [0.67, 0, 0.33, 1]],
                [[0, 0, 0.5, 1], [0.5, 0, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]],
                [[0, 0, 0.5, 0.5], [0.5, 0, 0.5, 0.5], [0, 0.5, 0.5, 0.5], [0.5, 0.5, 0.5, 0.5]],
                [[0, 0, 0.25, 1], [0.25, 0, 0.5, 1], [0.75, 0, 0.25, 1]]
            ]

            anchors.horizontalCenter: parent.horizontalCenter
            y: Theme.bottom ? 0 : 4
            width: grid.width + 24
            height: grid.height + 24 + foot.height

            Grid {
                id: grid

                x: 12
                y: 12
                columns: 3
                spacing: 12

                Repeater {
                    model: parent.parent.layouts

                    Item {
                        id: layout

                        required property var modelData

                        width: 112
                        height: 70

                        Repeater {
                            model: layout.modelData

                            Rectangle {
                                id: zone

                                required property var modelData

                                x: modelData[0] * layout.width + 2
                                y: modelData[1] * layout.height + 2
                                width: modelData[2] * layout.width - 4
                                height: modelData[3] * layout.height - 4
                                radius: Theme.size.control
                                color: area.containsMouse ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.1)
                                border.width: 1
                                border.color: area.containsMouse ? Theme.c.primary : Theme.stroke

                                MouseArea {
                                    id: area

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Panels.close();
                                        Quickshell.execDetached(["igris", "snap"].concat(zone.modelData.map(String)));
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                id: foot

                anchors.bottom: parent.bottom
                width: parent.width
                height: 40

                Button {
                    anchors.centerIn: parent
                    icon: "grid_view"
                    text: "Back to tiling"
                    onClicked: {
                        Panels.close();
                        Quickshell.execDetached(["igris", "snap", "tile"]);
                    }
                }
            }
        }
    }
}
