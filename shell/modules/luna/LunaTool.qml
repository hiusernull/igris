import QtQuick

Rectangle {
    id: root

    required property string label
    property string icon: ""
    property int direction: 0
    property bool compact: false
    property bool chosen: false
    readonly property bool hot: hit.containsMouse || activeFocus
    signal clicked

    width: content.implicitWidth + 12
    height: Math.max(30, Luna.text + 12)
    radius: 3
    activeFocusOnTab: true
    color: hit.pressed ? "#c3d6ed" : hot ? "#fffdf5" : chosen ? "#d8e6f7" : "transparent"
    border.color: hot || chosen ? "#316ac5" : "transparent"
    opacity: enabled ? 1 : 0.43

    Row {
        id: content

        anchors.centerIn: parent
        anchors.verticalCenterOffset: hit.pressed ? 1 : 0
        spacing: 4

        Rectangle {
            visible: root.direction !== 0
            width: 22
            height: 22
            radius: 11
            border.color: "#368321"
            gradient: Gradient {
                GradientStop { position: 0; color: "#d7f49c" }
                GradientStop { position: 0.44; color: "#75c438" }
                GradientStop { position: 1; color: "#29870c" }
            }

            Item {
                anchors.centerIn: parent
                width: 13
                height: 13
                rotation: root.direction > 0 ? 180 : 0

                Rectangle {
                    x: 1
                    y: 5
                    width: 12
                    height: 3
                    color: "white"
                }

                Repeater {
                    model: 2
                    Rectangle {
                        required property int index
                        y: index ? 7 : 3
                        width: 9
                        height: 3
                        rotation: index ? 45 : -45
                        color: "white"
                    }
                }
            }
        }

        LunaIcon {
            visible: !!root.icon
            name: root.icon
            size: 22
        }

        Text {
            visible: !root.compact
            anchors.verticalCenter: parent.verticalCenter
            text: root.label
            color: "#151515"
            font.family: Luna.face
            font.pixelSize: Luna.text
        }
    }

    MouseArea {
        id: hit

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.clicked()
    }

    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) clicked(); }
    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) clicked(); }
    Keys.onSpacePressed: event => { if (!event.isAutoRepeat) clicked(); }
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: if (enabled) clicked()
}
