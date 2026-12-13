import QtQuick
import qs.theme

Rectangle {
    id: root

    property var options: []
    property int current: -1
    property bool open: false
    property string placeholder: "Choose an app"

    signal picked(int index)

    implicitWidth: Math.max(160, label.implicitWidth + 48)
    implicitHeight: 32
    radius: Theme.size.control
    color: area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.09) : Theme.alpha(Theme.c.onSurface, 0.06)
    border.width: 1
    border.color: Theme.stroke

    Label {
        id: label

        x: 12
        anchors.verticalCenter: parent.verticalCenter
        text: root.options[root.current] ?? root.placeholder
        color: root.current < 0 ? Theme.c.onSurfaceVariant : Theme.c.onSurface
    }

    Icon {
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        name: "keyboard_arrow_down"
        size: 14
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            let top = root;
            while (top.parent && top.objectName !== "host")
                top = top.parent;
            root.open = true;
            list.createObject(top);
        }
    }

    Component {
        id: list

        MouseArea {
            id: sheet

            anchors.fill: parent
            z: 99
            onClicked: {
                root.open = false;
                sheet.destroy();
            }

            Rectangle {
                readonly property point at: root.mapToItem(parent, 0, 0)

                x: at.x - 4
                y: Math.max(8, Math.min(parent.height - height - 8, at.y - Math.max(0, root.current) * 34 - 4))
                width: root.width + 8
                height: Math.min(items.implicitHeight + 8, 360)
                radius: Theme.size.overlay
                color: Theme.c.surfaceContainerHigh
                border.width: 1
                border.color: Theme.stroke

                Shade {
                    radius: parent.radius
                    depth: 10
                }

                Flickable {
                    anchors.fill: parent
                    anchors.margins: 4
                    contentHeight: items.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: items

                        width: parent.width

                        Repeater {
                            model: root.options

                            Rectangle {
                                required property string modelData
                                required property int index

                                width: items.width
                                height: 34
                                radius: Theme.size.control
                                color: index === root.current ? Theme.alpha(Theme.c.onSurface, 0.07) : pick.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                                Rectangle {
                                    visible: parent.index === root.current
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 3
                                    height: 16
                                    radius: 1.5
                                    color: Theme.c.primary
                                }

                                Label {
                                    x: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: parent.modelData
                                }

                                MouseArea {
                                    id: pick

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        root.open = false;
                                        root.picked(parent.index);
                                        sheet.destroy();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
