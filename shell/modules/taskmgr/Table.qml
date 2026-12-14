import QtQuick
import Quickshell.Io
import qs.theme
import qs.components

Item {
    id: root

    required property string heading
    required property var command
    required property var columns
    property var rows: []
    property int picked: -1
    property var actions: []
    property int every: 0

    signal act(string action, var row)

    function refresh() {
        read.running = true;
    }

    onVisibleChanged: if (visible)
        refresh()
    Component.onCompleted: if (visible)
        refresh()

    Timer {
        interval: root.every
        running: root.every > 0 && root.visible
        repeat: true
        onTriggered: root.refresh()
    }

    Process {
        id: read

        command: root.command
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.rows = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Label {
        x: 24
        y: 16
        text: root.heading
        font.pixelSize: Theme.font.title + 4
        font.weight: Font.DemiBold
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 16
        y: 14
        spacing: 4

        Repeater {
            model: root.actions

            Button {
                required property var modelData

                icon: modelData[1]
                text: modelData[2]
                opacity: root.picked >= 0 ? 1 : 0.4
                onClicked: if (root.picked >= 0)
                    root.act(modelData[0], root.rows[root.picked])
            }
        }
    }

    Item {
        id: head

        y: 60
        width: parent.width
        height: 36

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.stroke
        }

        Repeater {
            model: root.columns

            Label {
                required property var modelData

                x: modelData[2] * head.width + 24
                anchors.verticalCenter: parent.verticalCenter
                text: modelData[1]
                color: Theme.c.onSurfaceVariant
                font.pixelSize: Theme.font.small + 1
            }
        }
    }

    ListView {
        anchors.top: head.bottom
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: root.rows

        delegate: Rectangle {
            id: line

            required property var modelData
            required property int index

            width: ListView.view.width
            height: 36
            color: root.picked === index ? Theme.alpha(Theme.c.primary, 0.14) : hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

            Repeater {
                model: root.columns

                Label {
                    required property var modelData
                    required property int index

                    x: modelData[2] * line.width + 24
                    width: (index + 1 < root.columns.length ? root.columns[index + 1][2] * line.width : line.width) - x - 12
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: {
                        const v = line.modelData[modelData[0]];
                        if (modelData[3])
                            return modelData[3](v);
                        return v === true ? "Enabled" : v === false ? "Disabled" : String(v ?? "");
                    }
                }
            }

            MouseArea {
                id: hit

                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.picked = line.index
            }
        }
    }
}
