import QtQuick
import qs.theme

Rectangle {
    id: root

    property alias text: input.text
    property alias echo: input.echoMode
    property string placeholder: ""
    property bool wrong: false

    signal accepted

    implicitWidth: 220
    implicitHeight: 32
    radius: Theme.mac ? 9 : Theme.size.control
    color: Theme.alpha(Theme.c.onSurface, 0.05)
    border.width: Theme.mac && input.activeFocus ? 2 : 1
    border.color: wrong ? Theme.c.error : Theme.mac && input.activeFocus ? Theme.macAccent : Theme.stroke

    Rectangle {
        visible: !Theme.mac
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width - 2
        height: input.activeFocus ? 2 : 1
        color: input.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
    }

    TextInput {
        id: input

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        color: Theme.c.onSurface
        selectionColor: Theme.c.primary
        selectedTextColor: Theme.c.onPrimary
        selectByMouse: true
        font.family: Theme.font.sans
        font.pixelSize: Theme.font.body
        Keys.onReturnPressed: root.accepted()
    }

    Text {
        visible: input.text === "" && !input.activeFocus
        anchors.fill: input
        verticalAlignment: Text.AlignVCenter
        text: root.placeholder
        color: Theme.c.onSurfaceVariant
        font: input.font
        elide: Text.ElideRight
    }
}
