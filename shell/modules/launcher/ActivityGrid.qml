import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Item {
    id: root

    required property var controller
    readonly property var apps: controller.entries
    readonly property int columns: Math.max(1, Math.min(6, Math.floor(width / 106)))
    readonly property int rows: Math.max(1, Math.min(4, Math.floor((height - 22) / 93)))
    readonly property int capacity: columns * rows
    readonly property int pages: Math.ceil(apps.length / capacity)
    readonly property int page: Math.floor(selected / capacity)
    readonly property int cw: Math.min(165, (width - 32) / columns)
    readonly property int ch: Math.min(142, (height - 24) / rows)
    property int selected: 0
    readonly property var current: apps[selected]

    function choose() {
        Search.launch(current);
    }

    function move(dx, dy) {
        selected = Math.max(0, Math.min(apps.length - 1, selected + dx + dy * columns));
    }

    function pageBy(by) {
        selected = Math.max(0, Math.min(pages - 1, page + by)) * capacity;
    }

    MouseArea {
        anchors.fill: parent
        onWheel: event => root.pageBy(event.angleDelta.y < 0 ? 1 : -1)
        onClicked: root.controller.toggleApps()
    }

    Repeater {
        model: root.visible ? root.apps.slice(root.page * root.capacity, (root.page + 1) * root.capacity) : []

        Rectangle {
            id: cell
            required property int index
            required property var modelData
            readonly property int pixels: Math.min(78, root.ch - 38, root.cw - 30)
            x: (root.width - root.cw * root.columns) / 2 + index % root.columns * root.cw + 4
            y: (root.height - 24 - root.ch * root.rows) / 2 + Math.floor(index / root.columns) * root.ch + 3
            width: root.cw - 8
            height: root.ch - 6
            color: hit.containsMouse || (root.controller.keyboard && !root.controller.inDash && root.current === modelData) ? "#424246" : "transparent"
            radius: 18

            IconImage {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -11
                implicitSize: cell.pixels
                source: Quickshell.iconPath(cell.modelData.icon || "preferences-system", "application-x-executable")
            }

            Text {
                width: parent.width - 8
                x: 4
                y: (parent.height + cell.pixels) / 2 - 5
                text: cell.modelData.name
                textFormat: Text.PlainText
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body
                horizontalAlignment: Text.AlignHCenter
                color: "white"
                elide: Text.ElideRight
            }

            MouseArea {
                id: hit
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton)
                        root.controller.menu(cell.modelData, mapToItem(root.controller, width / 2, height / 2));
                    else
                        Search.launch(cell.modelData);
                }
            }
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        visible: root.pages > 1

        Repeater {
            model: root.pages
            Item {
                required property int index
                width: Math.min(24, root.width / root.pages)
                height: 22
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.index === root.page ? 10 : 7
                    height: width
                    radius: width / 2
                    color: parent.index === root.page ? "white" : "#97979b"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.pageBy(parent.index - root.page)
                }
            }
        }
    }
}
