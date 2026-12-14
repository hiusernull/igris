import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.services
import qs.theme

Rectangle {
    id: root

    required property var controller
    readonly property var items: {
        const pins = Settings.gnomeFavorites.map(id => Search.apps.find(a => a.id === id)).filter(Boolean).map(entry => ({ entry }));
        for (const win of Windows.list) {
            const entry = Windows.entry(win);
            const item = pins.find(p => entry ? p.entry?.id === entry.id : p.win?.app === win.app);
            if (!item)
                pins.push({ entry, win });
            else if (!item.win || win.focused)
                item.win = win;
        }
        return pins;
    }
    readonly property int unit: controller.compact ? 48 : 64
    readonly property var current: items[list.currentIndex]?.entry ?? null

    function move(by) {
        list.currentIndex = (list.currentIndex + by + list.count) % list.count;
    }

    function choose() {
        const item = items[list.currentIndex];
        if (!item)
            controller.toggleApps();
        else if (item.win) {
            Windows.focus(item.win.id);
            Panels.close();
        } else
            Search.launch(item.entry);
    }

    width: Math.min(controller.width - 18, (items.length + 1) * unit + 28)
    height: unit + 16
    radius: controller.compact ? 20 : 26
    color: "#444448"
    border.color: "#58585c"

    ListView {
        id: list

        anchors.fill: parent
        anchors.margins: 8
        orientation: ListView.Horizontal
        clip: true
        model: root.items.length + 1
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 120

        delegate: Item {
            id: slot

            required property int index
            readonly property var item: root.items[index]
            readonly property string title: item?.entry?.name || item?.win?.app || "Show Apps"
            width: root.unit + (item ? 0 : 12)
            height: root.unit

            Rectangle {
                visible: !slot.item && slot.index > 0
                x: 5
                y: 7
                width: 1
                height: parent.height - 14
                color: "#6d6d71"
            }

            Rectangle {
                anchors.right: parent.right
                width: root.unit
                height: root.unit
                radius: 15
                color: hover.containsMouse || (!slot.item && root.controller.apps) ? "#66666a" : "transparent"
                border.color: root.controller.inDash && list.currentIndex === slot.index ? "#90bdf6" : "transparent"
                border.width: 2

                IconImage {
                    anchors.centerIn: parent
                    visible: !!slot.item
                    implicitSize: Math.round(root.unit * 0.75)
                    source: slot.item ? Quickshell.iconPath(slot.item.entry?.icon || slot.item.win?.app || "", "application-x-executable") : ""
                }

                Rectangle {
                    visible: !!slot.item?.win
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - 5
                    width: 4
                    height: 4
                    radius: 2
                    color: "white"
                }

                Item {
                    anchors.centerIn: parent
                    visible: !slot.item
                    width: 28
                    height: width

                    Repeater {
                        model: 9
                        Rectangle {
                            required property int index
                            width: 6
                            height: 6
                            radius: 3
                            color: "white"
                            x: index % 3 * 11
                            y: Math.floor(index / 3) * 11
                        }
                    }
                }

                MouseArea {
                    id: hover

                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onEntered: {
                        root.label = slot.title;
                        root.position = mapToItem(root, width / 2, 0).x;
                    }
                    onExited: root.label = ""
                    onClicked: mouse => {
                        list.currentIndex = slot.index;
                        if (mouse.button === Qt.RightButton)
                            root.controller.menu(root.current, mapToItem(root.controller, width / 2, 0));
                        else if (mouse.button === Qt.MiddleButton && root.current)
                            Search.launch(root.current);
                        else
                            root.choose();
                    }
                }
            }
        }
    }

    property string label
    property real position

    Rectangle {
        visible: !!root.label && !root.controller.context
        x: Math.max(0, Math.min(root.width - width, root.position - width / 2))
        y: -height - 8
        width: caption.implicitWidth + 22
        height: caption.implicitHeight + 13
        radius: 11
        color: "#171719"

        Text {
            id: caption

            anchors.centerIn: parent
            text: root.label
            textFormat: Text.PlainText
            color: "white"
            font.family: Theme.font.sans
            font.pixelSize: Theme.font.body
        }
    }
}
