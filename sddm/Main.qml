import QtQuick
import SddmComponents 2.0

Rectangle {
    id: root

    readonly property color surface: config.surface || "#141218"
    readonly property color container: config.surfaceContainer || "#211f26"
    readonly property color high: config.surfaceContainerHigh || "#2b2930"
    readonly property color text: config.onSurface || "#e6e0e9"
    readonly property color muted: config.onSurfaceVariant || "#cac4d0"
    readonly property color accent: config.primary || "#d0bcff"
    readonly property color onAccent: config.onPrimary || "#381e72"
    readonly property color danger: config.error || "#f2b8b5"
    readonly property bool fluent: config.style === "windows"
    property int session: sessionModel.lastIndex
    property int user: Math.max(0, users.indexOf(userModel.lastUser))
    property var users: []
    property var sessions: []
    property string message: ""
    property bool busy: false

    function login() {
        if (busy || secret.text === "")
            return;
        busy = true;
        message = "";
        sddm.login(users[user] ?? userModel.lastUser, secret.text, session);
    }

    width: 1920
    height: 1080
    color: surface

    Repeater {
        model: userModel

        Item {
            required property string name

            Component.onCompleted: root.users = root.users.concat([name])
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.busy = false;
            root.message = "Wrong password";
            secret.text = "";
            secret.forceActiveFocus();
            shake.start();
        }

        function onLoginSucceeded() {
            root.message = "";
        }
    }

    Image {
        anchors.fill: parent
        source: config.background || ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
    }

    Rectangle {
        anchors.fill: parent
        color: Qt.alpha(config.scrim || "#000000", 0.35)
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.14
        spacing: 4

        Text {
            id: clock

            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(new Date(), "HH:mm")
            color: root.text
            font.family: "Inter"
            font.pixelSize: 104
            font.weight: Font.Light
        }

        Text {
            id: day

            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(new Date(), "dddd, d MMMM")
            color: root.muted
            font.family: "Inter"
            font.pixelSize: 20
        }

        Timer {
            interval: 1000
            repeat: true
            running: true
            onTriggered: {
                clock.text = Qt.formatTime(new Date(), "HH:mm");
                day.text = Qt.formatDate(new Date(), "dddd, d MMMM");
            }
        }
    }

    Rectangle {
        id: card

        anchors.centerIn: parent
        anchors.verticalCenterOffset: 80
        width: 380
        height: form.implicitHeight + 48
        radius: 28
        color: Qt.alpha(root.container, 0.92)
        border.width: 1
        border.color: Qt.alpha(root.text, 0.08)

        SequentialAnimation {
            id: shake

            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -10; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 10; duration: 70 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -6; duration: 60 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }

        Column {
            id: form

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 14

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 72
                height: 72
                radius: 36
                color: root.accent

                Text {
                    anchors.centerIn: parent
                    text: (root.users[root.user] ?? "?").charAt(0).toUpperCase()
                    color: root.onAccent
                    font.family: "Inter"
                    font.pixelSize: 32
                    font.weight: Font.DemiBold
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.users[root.user] ?? userModel.lastUser
                color: root.text
                font.family: "Inter"
                font.pixelSize: 18
                font.weight: Font.DemiBold

                MouseArea {
                    anchors.fill: parent
                    enabled: root.users.length > 1
                    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: root.user = (root.user + 1) % root.users.length
                }
            }

            Rectangle {
                width: parent.width
                height: 48
                radius: 24
                color: root.high
                border.width: root.message ? 2 : 0
                border.color: root.danger

                TextInput {
                    id: secret

                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 52
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    color: root.text
                    selectionColor: root.accent
                    font.family: "Inter"
                    font.pixelSize: 16
                    focus: !root.fluent
                    clip: true
                    enabled: !root.busy && !root.fluent
                    Keys.onReturnPressed: root.login()
                    Keys.onEnterPressed: root.login()
                    Component.onCompleted: if (!root.fluent)
                        forceActiveFocus()

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !secret.text
                        text: root.busy ? "Signing in…" : "Password"
                        color: root.muted
                        font: secret.font
                    }
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 36
                    height: 36
                    radius: 18
                    color: secret.text ? root.accent : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "arrow_forward"
                        color: secret.text ? root.onAccent : root.muted
                        font.family: "Material Symbols Rounded"
                        font.pixelSize: 20
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.login()
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: text !== ""
                text: root.message || (keyboard.capsLock ? "Caps Lock is on" : "")
                color: root.message ? root.danger : root.muted
                font.family: "Inter"
                font.pixelSize: 13
            }
        }
    }

    Row {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 8

        Rectangle {
            width: sessionLabel.implicitWidth + 32
            height: 40
            radius: 20
            color: Qt.alpha(root.container, 0.92)

            Text {
                id: sessionLabel

                anchors.centerIn: parent
                text: root.sessions[root.session] ?? "Session"
                color: root.text
                font.family: "Inter"
                font.pixelSize: 13
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: root.session = (root.session + 1) % Math.max(1, root.sessions.length)
            }
        }
    }

    Repeater {
        model: sessionModel

        Item {
            required property string name

            Component.onCompleted: root.sessions = root.sessions.concat([name])
        }
    }

    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 8

        Repeater {
            model: [
                { glyph: "bedtime", run: () => sddm.suspend(), show: sddm.canSuspend },
                { glyph: "restart_alt", run: () => sddm.reboot(), show: sddm.canReboot },
                { glyph: "power_settings_new", run: () => sddm.powerOff(), show: sddm.canPowerOff }
            ]

            Rectangle {
                required property var modelData

                visible: modelData.show
                width: 40
                height: 40
                radius: 20
                color: hover.containsMouse ? root.high : Qt.alpha(root.container, 0.92)

                Text {
                    anchors.centerIn: parent
                    text: parent.modelData.glyph
                    color: root.text
                    font.family: "Material Symbols Rounded"
                    font.pixelSize: 20
                }

                MouseArea {
                    id: hover

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: parent.modelData.run()
                }
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: root.fluent
        z: 100
        focus: root.fluent

        sourceComponent: Fluent {
            accent: root.accent
            onAccent: root.onAccent
            text: root.text
            danger: root.danger
            Component.onCompleted: forceActiveFocus()
        }
    }
}
