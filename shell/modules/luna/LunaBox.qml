import QtQuick
import qs.services

Item {
    id: root

    property string title: ""
    property int boxWidth: 440
    property int boxHeight: 360
    property bool task: false
    default property alias content: holder.data

    anchors.fill: parent

    Rectangle {
        id: box

        width: Math.min(root.boxWidth, parent.width - 16)
        height: Math.min(root.boxHeight, parent.height - 8)
        color: "#ece9d8"
        border.width: 2
        border.color: Luna.blueEdge
        anchors.horizontalCenter: root.task ? undefined : parent.horizontalCenter
        anchors.verticalCenter: root.task ? undefined : parent.verticalCenter
        anchors.bottom: root.task ? parent.bottom : undefined
        x: root.task ? Math.max(8, Math.min(Panels.at - width / 2, parent.width - width - 8)) : 0

        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id: caption

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 26
            gradient: Gradient {
                GradientStop { position: 0; color: Luna.blueTop }
                GradientStop { position: 1; color: Luna.blueBottom }
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: "#ffffff"
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
                font.bold: true
            }
        }

        Item {
            id: holder

            anchors.top: caption.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.margins: 12
        }
    }
}
