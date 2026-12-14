import QtQuick

Rectangle {
    id: root

    property string label: ""
    property bool enabled: true
    signal clicked

    implicitWidth: Math.max(78, caption.implicitWidth + 22)
    implicitHeight: 24
    radius: 2
    color: !enabled ? "#e4e0d4" : area.containsMouse ? "#fffdf6" : "#f7f4ea"
    border.width: 1
    border.color: enabled ? "#003c74" : "#b0aa9a"
    opacity: enabled ? 1 : 0.7

    Text {
        id: caption

        anchors.centerIn: parent
        text: root.label
        color: Luna.ink
        font.family: Luna.face
        font.pixelSize: Luna.text
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        enabled: root.enabled
        onClicked: root.clicked()
    }

    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: if (enabled)
        root.clicked()
}
