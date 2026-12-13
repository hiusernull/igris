import QtQuick
import QtQuick.Effects

Item {
    id: root

    required property color accent
    required property color onAccent
    required property color text
    required property color danger
    property bool signing: false
    property bool menu: false
    property int user: Math.max(0, users.indexOf(userModel.lastUser))
    property int session: sessionModel.lastIndex
    property var users: []
    property var names: []
    property var icons: []
    property string message: ""
    property bool busy: false
    property date now: new Date()

    function glyph(code) {
        return String.fromCodePoint(code);
    }

    function login() {
        if (busy || secret.text === "")
            return;
        busy = true;
        message = "";
        sddm.login(users[user] ?? userModel.lastUser, secret.text, session);
    }

    function wake() {
        if (signing)
            return;
        signing = true;
        secret.forceActiveFocus();
    }

    focus: true
    Keys.onPressed: event => {
        if (!signing) {
            wake();
            event.accepted = true;
        }
    }

    FontLoader {
        id: icons

        source: "FluentSystemIcons-Regular.ttf"
    }

    Timer {
        running: true
        repeat: true
        interval: 1000
        onTriggered: root.now = new Date()
    }

    Timer {
        running: root.signing && secret.text === "" && !root.busy
        interval: 30000
        onTriggered: {
            root.signing = false;
            root.menu = false;
            root.forceActiveFocus();
        }
    }

    Repeater {
        model: userModel

        Item {
            required property string name
            required property string realName
            required property string icon

            Component.onCompleted: {
                root.users = root.users.concat([name]);
                root.names = root.names.concat([realName || name]);
                root.icons = root.icons.concat([icon]);
            }
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.busy = false;
            root.message = "The password is incorrect. Try again.";
            secret.text = "";
            secret.forceActiveFocus();
        }
    }

    Image {
        anchors.fill: parent
        source: config.background || ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.signing ? 0.45 : 0.08

        Behavior on opacity {
            NumberAnimation {
                duration: 250
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.signing ? root.menu = false : root.wake()
        onWheel: root.wake()
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.signing ? -height : parent.height * 0.12
        opacity: root.signing ? 0 : 1

        Behavior on y {
            NumberAnimation {
                duration: 300
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: 200
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(root.now, "HH:mm")
            color: "#ffffff"
            font.family: "Inter"
            font.pixelSize: 124
            font.weight: Font.DemiBold
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(root.now, "dddd, MMMM d")
            color: "#ffffff"
            font.family: "Inter"
            font.pixelSize: 24
        }
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -40
        spacing: 16
        opacity: root.signing ? 1 : 0
        visible: opacity > 0

        Behavior on opacity {
            NumberAnimation {
                duration: 250
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 176
            height: 176
            radius: 88
            color: Qt.rgba(1, 1, 1, 0.18)

            Image {
                id: face

                anchors.fill: parent
                source: root.icons[root.user] ?? ""
                fillMode: Image.PreserveAspectCrop
                visible: false
            }

            Rectangle {
                id: round

                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }

            MultiEffect {
                anchors.fill: parent
                source: face
                maskEnabled: true
                maskSource: round
                visible: face.status === Image.Ready
            }

            Text {
                visible: face.status !== Image.Ready
                anchors.centerIn: parent
                text: root.glyph(62910)
                color: "#ffffff"
                font.family: icons.name
                font.pixelSize: 88
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.names[root.user] ?? ""
            color: "#ffffff"
            font.family: "Inter"
            font.pixelSize: 28
            font.weight: Font.DemiBold
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 296
            height: 36
            radius: 4
            color: secret.activeFocus ? "#1f1f1f" : Qt.rgba(1, 1, 1, 0.7)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.2)

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 2
                height: secret.activeFocus ? 2 : 1
                color: secret.activeFocus ? root.accent : Qt.rgba(0, 0, 0, 0.5)
            }

            TextInput {
                id: secret

                anchors.left: parent.left
                anchors.right: go.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: activeFocus ? "#ffffff" : "#000000"
                font.family: "Inter"
                font.pixelSize: 14
                enabled: !root.busy
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
                Keys.onEscapePressed: {
                    text = "";
                    root.signing = false;
                    root.forceActiveFocus();
                }

                Text {
                    visible: secret.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Password"
                    color: secret.activeFocus ? "#a0a0a0" : "#5c5c5c"
                    font: secret.font
                }
            }

            Rectangle {
                id: go

                anchors.right: parent.right
                anchors.rightMargin: 3
                anchors.verticalCenter: parent.verticalCenter
                width: 30
                height: 28
                radius: 3
                color: tap.containsMouse ? root.accent : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: root.glyph(61826)
                    color: tap.containsMouse ? root.onAccent : secret.activeFocus ? "#ffffff" : "#000000"
                    font.family: icons.name
                    font.pixelSize: 16
                }

                MouseArea {
                    id: tap

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.login()
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.message !== "" || root.busy
            text: root.busy ? "Welcome" : root.message
            color: "#ffffff"
            font.family: "Inter"
            font.pixelSize: 14
        }
    }

    Column {
        visible: root.signing && root.users.length > 1
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 4

        Repeater {
            model: root.users.length

            Rectangle {
                required property int index

                width: 240
                height: 52
                radius: 4
                color: index === root.user ? Qt.rgba(1, 1, 1, 0.2) : pick.containsMouse ? Qt.rgba(1, 1, 1, 0.1) : "transparent"

                Rectangle {
                    id: small

                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: 36
                    height: 36
                    radius: 18
                    color: Qt.rgba(1, 1, 1, 0.2)

                    Text {
                        anchors.centerIn: parent
                        text: root.glyph(62910)
                        color: "#ffffff"
                        font.family: icons.name
                        font.pixelSize: 18
                    }
                }

                Text {
                    anchors.left: small.right
                    anchors.leftMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.names[parent.index] ?? ""
                    color: "#ffffff"
                    font.family: "Inter"
                    font.pixelSize: 14
                }

                MouseArea {
                    id: pick

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        root.user = parent.index;
                        secret.text = "";
                        root.message = "";
                        secret.forceActiveFocus();
                    }
                }
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 4

        Repeater {
            model: root.signing ? [[62298, "session"], [63661, "net"], [61700, "ease"], [62991, "power"]] : [[63661, "net"], [57668, "battery"]]

            Rectangle {
                required property var modelData

                width: 40
                height: 40
                radius: 4
                color: hover.containsMouse && root.signing ? Qt.rgba(1, 1, 1, 0.12) : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: root.glyph(parent.modelData[0])
                    color: "#ffffff"
                    font.family: icons.name
                    font.pixelSize: 20
                }

                MouseArea {
                    id: hover

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (!root.signing)
                            return root.wake();
                        if (parent.modelData[1] === "power")
                            root.menu = !root.menu;
                        else if (parent.modelData[1] === "session")
                            root.session = (root.session + 1) % Math.max(1, sessionModel.rowCount());
                    }
                }
            }
        }
    }

    Text {
        visible: root.signing && sessionModel.rowCount() > 1
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 196
        anchors.bottomMargin: 36
        text: sessionName.text
        color: "#ffffff"
        font.family: "Inter"
        font.pixelSize: 13
    }

    Repeater {
        model: sessionModel

        Item {
            required property int index
            required property string name

            Binding {
                when: parent.index === root.session
                target: sessionName
                property: "text"
                value: parent.name
            }
        }
    }

    Text {
        id: sessionName

        visible: false
    }

    Rectangle {
        visible: root.menu
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 24
        anchors.bottomMargin: 72
        width: 200
        height: options.implicitHeight + 8
        radius: 8
        color: "#2c2c2c"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.1)

        Column {
            id: options

            x: 4
            y: 4
            width: parent.width - 8

            Repeater {
                model: [[63614, "Sleep", sddm.canSuspend, () => sddm.suspend()], [62991, "Shut down", sddm.canPowerOff, () => sddm.powerOff()], [61758, "Restart", sddm.canReboot, () => sddm.reboot()]]

                Rectangle {
                    required property var modelData

                    visible: modelData[2]
                    width: options.width
                    height: 36
                    radius: 4
                    color: choose.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"

                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.glyph(parent.modelData[0])
                        color: "#ffffff"
                        font.family: icons.name
                        font.pixelSize: 16
                    }

                    Text {
                        x: 40
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData[1]
                        color: "#ffffff"
                        font.family: "Inter"
                        font.pixelSize: 14
                    }

                    MouseArea {
                        id: choose

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: parent.modelData[3]()
                    }
                }
            }
        }
    }
}
