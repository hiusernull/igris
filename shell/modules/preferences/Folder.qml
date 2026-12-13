import QtQuick
import qs.theme
import qs.components

Rectangle {
    id: root

    property string icon
    property string title
    property string value
    property string fallback

    signal saved(string text)

    implicitHeight: 84
    radius: 8
    color: Theme.c.surfaceContainer

    Icon {
        id: glyph

        x: 20
        y: 16
        text: root.icon
        size: 20
        color: Theme.c.onSurfaceVariant
    }

    Label {
        anchors.left: glyph.right
        anchors.leftMargin: 14
        y: 14
        text: root.title
        font.weight: Font.Medium
    }

    Rectangle {
        anchors.left: glyph.right
        anchors.right: parent.right
        anchors.leftMargin: 14
        anchors.rightMargin: 10
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 6
        height: 36
        radius: Theme.size.round
        color: Theme.c.surfaceContainerHigh
        border.width: field.activeFocus ? 1 : 0
        border.color: Theme.c.primary

        TextInput {
            id: field

            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            verticalAlignment: TextInput.AlignVCenter
            text: root.value
            color: Theme.c.onSurface
            font.family: Theme.font.mono
            font.pixelSize: Theme.font.small
            clip: true
            onEditingFinished: if (text !== root.value)
                root.saved(text.trim())

            Label {
                visible: !field.text
                anchors.verticalCenter: parent.verticalCenter
                text: root.fallback
                color: Theme.c.onSurfaceVariant
                font.family: Theme.font.mono
                font.pixelSize: Theme.font.small
            }
        }
    }
}
