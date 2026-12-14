import QtQuick
import qs.services

Item {
    id: root

    property string title: ""
    property string icon: ""
    property int boxWidth: 440
    property int boxHeight: 360
    property bool task: false
    property int position: 0
    default property alias content: holder.data

    anchors.fill: parent

    Rectangle {
        id: box

        width: Math.min(root.boxWidth, parent.width - 16)
        height: Math.min(root.boxHeight, parent.height - 8)
        color: "#ece9d8"
        topLeftRadius: 7
        topRightRadius: 7
        border.width: 3
        border.color: Luna.blueEdge
        anchors.horizontalCenter: root.task ? undefined : parent.horizontalCenter
        anchors.verticalCenter: root.task ? undefined : parent.verticalCenter
        anchors.bottom: root.task ? parent.bottom : undefined
        x: root.task ? Math.max(0, Math.min(root.position - width / 2, parent.width - width)) : 0

        MouseArea {
            anchors.fill: parent
        }

        Rectangle {
            id: caption

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: 28
            topLeftRadius: 7
            topRightRadius: 7
            gradient: Gradient {
                GradientStop { position: 0; color: "#0055dd" }
                GradientStop { position: 0.08; color: "#3987ff" }
                GradientStop { position: 0.24; color: "#0868f3" }
                GradientStop { position: 0.85; color: "#0055ed" }
                GradientStop { position: 1; color: "#003dbd" }
            }

            LunaIcon {
                x: 6
                anchors.verticalCenter: parent.verticalCenter
                visible: !!root.icon
                name: root.icon
                size: 17
            }

            Text {
                anchors.left: parent.left
                anchors.leftMargin: root.icon ? 28 : 8
                anchors.right: parent.right
                anchors.rightMargin: 30
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: "#ffffff"
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text + 2
                style: Text.Raised
                styleColor: "#00359e"
                font.bold: true
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                radius: 3
                border.color: "white"
                gradient: Gradient {
                    GradientStop { position: 0; color: closeHit.containsMouse ? "#ffad8e" : "#ee8466" }
                    GradientStop { position: 1; color: "#ce2c0d" }
                }

                Text {
                    anchors.centerIn: parent
                    text: "×"
                    color: "white"
                    font.family: Luna.face
                    font.bold: true
                    font.pixelSize: 20
                }

                MouseArea {
                    id: closeHit

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: Panels.close()
                }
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
