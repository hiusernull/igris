import QtQuick
import qs.theme

Item {
    id: root

    property string title: ""
    property string detail: ""
    default property alias trailing: tail.data

    implicitHeight: 44

    Column {
        anchors.left: parent.left
        anchors.right: tail.left
        anchors.leftMargin: 6
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter

        Label {
            width: parent.width
            text: root.title
            font.pixelSize: Theme.font.title
            font.weight: Font.DemiBold
        }

        Label {
            width: parent.width
            visible: text !== ""
            text: root.detail
            color: Theme.c.onSurfaceVariant
            font.pixelSize: Theme.font.small
        }
    }

    Row {
        id: tail

        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
    }
}
