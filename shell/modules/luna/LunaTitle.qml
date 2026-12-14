import QtQuick

Rectangle {
    id: root

    required property string title
    required property bool maximized
    signal minimize
    signal toggle
    signal close

    height: Math.max(29, Luna.text + 13)
    topLeftRadius: maximized ? 0 : 7
    topRightRadius: topLeftRadius
    gradient: Gradient {
        GradientStop { position: 0; color: "#0055dd" }
        GradientStop { position: 0.08; color: "#3987ff" }
        GradientStop { position: 0.24; color: "#0868f3" }
        GradientStop { position: 0.85; color: "#0055ed" }
        GradientStop { position: 1; color: "#003dbd" }
    }

    MouseArea {
        anchors.fill: parent
        onDoubleClicked: root.toggle()
    }

    LunaIcon {
        x: 6
        anchors.verticalCenter: parent.verticalCenter
        name: "preferences-system"
        size: 17

        MouseArea {
            anchors.fill: parent
            onDoubleClicked: root.close()
        }
    }

    Text {
        x: 28
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, buttons.x - x - 6)
        text: root.title
        textFormat: Text.PlainText
        color: "white"
        elide: Text.ElideRight
        font.family: Luna.face
        font.pixelSize: Luna.text + 2
        style: Text.Raised
        styleColor: "#00359e"
        font.bold: true
    }

    Row {
        id: buttons

        anchors.right: parent.right
        anchors.rightMargin: 5
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Repeater {
            model: 3

            Rectangle {
                id: button

                required property int index
                readonly property bool red: index === 2
                readonly property bool restore: index === 1 && root.maximized
                readonly property color base: red ? "#da3512" : "#135bee"
                readonly property bool lit: hit.containsMouse || activeFocus
                width: 21
                height: 21
                radius: 3
                border.color: "white"
                activeFocusOnTab: true
                gradient: Gradient {
                    GradientStop { position: 0; color: hit.pressed ? Qt.darker(button.base) : button.red ? "#ffa087" : "#99bfff" }
                    GradientStop { position: 0.66; color: button.lit ? Qt.lighter(button.base, 1.26) : button.base }
                    GradientStop { position: 1; color: Qt.darker(button.base, 1.2) }
                }

                function invoke() {
                    if (index === 0)
                        root.minimize();
                    else if (index === 1)
                        root.toggle();
                    else
                        root.close();
                }

                Rectangle {
                    visible: button.index === 0
                    x: 5
                    y: 14
                    width: 8
                    height: 3
                    color: "white"
                }

                Rectangle {
                    visible: button.index === 1
                    x: button.restore ? 8 : 5
                    y: button.restore ? 4 : 5
                    width: button.restore ? 9 : 11
                    height: width
                    color: "transparent"
                    border.color: "white"

                    Rectangle {
                        width: parent.width
                        height: 3
                        color: "white"
                    }
                }

                Rectangle {
                    visible: button.restore
                    x: 4
                    y: 8
                    width: 9
                    height: 9
                    color: button.base
                    border.color: "white"

                    Rectangle {
                        width: parent.width
                        height: 3
                        color: "white"
                    }
                }

                Repeater {
                    model: button.red ? 2 : 0
                    Rectangle {
                        required property int index
                        anchors.centerIn: parent
                        width: 14
                        height: 2
                        color: "white"
                        rotation: index ? 45 : -45
                    }
                }

                MouseArea {
                    id: hit

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: button.invoke()
                }

                Keys.onReturnPressed: event => { if (!event.isAutoRepeat) invoke(); }
                Keys.onEnterPressed: event => { if (!event.isAutoRepeat) invoke(); }
                Keys.onSpacePressed: event => { if (!event.isAutoRepeat) invoke(); }
                Accessible.role: Accessible.Button
                Accessible.name: red ? "Close" : index === 0 ? "Minimize" : restore ? "Restore" : "Maximize"
                Accessible.onPressAction: invoke()
            }
        }
    }
}
