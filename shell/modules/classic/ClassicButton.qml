import QtQuick

Bevel {
    id: button
    property string text: ""
    property string icon: ""
    property bool chosen: false
    property bool strong: false
    signal clicked()

    width: 76
    height: 23
    activeFocusOnTab: true
    sunken: hit.pressed || chosen
    Keys.onSpacePressed: event => { if (!event.isAutoRepeat) clicked(); }
    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) clicked(); }
    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) clicked(); }

    Rectangle {
        visible: button.activeFocus || button.strong
        anchors.fill: parent
        anchors.margins: -1
        color: "transparent"
        border.color: "black"
    }

    Row {
        anchors.centerIn: parent
        anchors.horizontalCenterOffset: button.sunken ? 1 : 0
        anchors.verticalCenterOffset: button.sunken ? 1 : 0
        spacing: 3

        ClassicIcon {
            visible: !!button.icon
            icon: button.icon
        }
        ClassicText {
            text: button.text
            font.bold: !!button.icon || button.width < 20
            font.pixelSize: button.icon ? 13 : 12
            color: button.enabled ? "black" : "#808080"
        }
    }

    MouseArea {
        id: hit
        anchors.fill: parent
        onClicked: button.clicked()
    }
}
