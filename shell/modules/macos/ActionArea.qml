import QtQuick
import qs.theme

MouseArea {
    id: root

    required property string label
    signal invoke()

    anchors.fill: parent
    activeFocusOnTab: true
    hoverEnabled: true
    Accessible.name: label
    Accessible.role: Accessible.Button
    Accessible.onPressAction: invoke()
    onClicked: invoke()
    Keys.onSpacePressed: invoke()
    Keys.onReturnPressed: invoke()
    Keys.onEnterPressed: invoke()

    Rectangle {
        anchors.fill: parent
        visible: root.activeFocus
        color: "transparent"
        radius: Math.min(height / 2, 12)
        border.color: Theme.macAccent
        border.width: 2
    }
}
