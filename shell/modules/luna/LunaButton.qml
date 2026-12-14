import QtQuick

Rectangle {
    id: root

    property string label: ""
    signal clicked

    implicitWidth: Math.max(78, caption.implicitWidth + 22)
    implicitHeight: 24
    radius: 3
    activeFocusOnTab: true
    Keys.onSpacePressed: event => { if (!event.isAutoRepeat) clicked(); }
    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) clicked(); }
    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) clicked(); }
    gradient: Gradient {
        GradientStop { position: 0; color: area.pressed ? "#c8c5b5" : "#ffffff" }
        GradientStop { position: 0.7; color: area.pressed ? "#edead9" : "#f5f4ee" }
        GradientStop { position: 1; color: area.pressed ? "#ffffff" : "#dedbd0" }
    }
    border.width: 1
    border.color: enabled ? "#003c74" : "#b0aa9a"
    opacity: enabled ? 1 : 0.7

    Rectangle {
        anchors.fill: parent
        anchors.margins: 1
        radius: 2
        color: "transparent"
        border.width: 2
        border.color: area.containsMouse ? "#f1b553" : root.activeFocus ? "#7ab3f0" : "transparent"
    }

    Text {
        id: caption

        anchors.centerIn: parent
        text: root.label
        color: "#000000"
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
