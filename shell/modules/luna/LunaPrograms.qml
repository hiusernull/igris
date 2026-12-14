import QtQuick
import Quickshell

Rectangle {
    id: root

    required property var entries
    required property int selected
    required property real available
    readonly property int rowHeight: Math.max(22, Luna.text + 8)
    readonly property real offset: selected * rowHeight - list.contentY
    signal point(int index)
    signal choose(int index, bool pin)

    width: Math.min(211, Math.floor(parent.width / 2))
    height: Math.min(available, Math.max(1, entries.length) * rowHeight + 6)
    color: Luna.paper
    border.color: "#4282d6"

    Rectangle {
        x: 1
        y: 1
        width: 3
        height: parent.height - 2
        color: "#2b68cf"
    }

    Text {
        anchors.centerIn: parent
        visible: !root.entries.length
        text: "(Empty)"
        color: "#777777"
        font.family: Luna.face
        font.pixelSize: Luna.text
    }

    ListView {
        id: list

        anchors.fill: parent
        anchors.margins: 3
        anchors.leftMargin: 5
        clip: true
        currentIndex: root.selected
        model: root.entries
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: 0

        delegate: Rectangle {
            id: row

            required property var modelData
            required property int index
            readonly property bool hot: root.selected === index
            width: list.width
            height: root.rowHeight
            color: hot ? Luna.highlight : "transparent"

            LunaIcon {
                x: 4
                anchors.verticalCenter: parent.verticalCenter
                size: 16
                name: row.modelData.icon || "application-x-executable"
                app: row.modelData.id ?? ""
            }

            Text {
                x: 26
                width: parent.width - 43
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.name
                color: row.hot ? "white" : "black"
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Text {
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.apps ? "▸" : ""
                color: row.hot ? "white" : "black"
            }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPositionChanged: root.point(row.index)
                onClicked: mouse => root.choose(row.index, mouse.button === Qt.RightButton)
            }
        }
    }
}
