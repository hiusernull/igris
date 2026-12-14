import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunasound"
    when: Theme.layout === "luna"
    dim: false

    content: FocusScope {
        id: scope

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()
        Keys.onLeftPressed: Audio.step(-0.05)
        Keys.onRightPressed: Audio.step(0.05)
        Keys.onReturnPressed: Audio.toggleMute()
        Keys.onEnterPressed: Audio.toggleMute()

        Rectangle {
            anchors.bottom: parent.bottom
            x: Math.max(8, Math.min(Panels.at - width + 16, parent.width - width - 8))
            width: 230
            height: 108
            color: "#ece9d8"
            border.width: 2
            border.color: Luna.blueEdge

            Rectangle {
                id: caption

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 24
                gradient: Gradient {
                    GradientStop { position: 0; color: Luna.blueTop }
                    GradientStop { position: 1; color: Luna.blueBottom }
                }

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Volume"
                    color: "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    font.bold: true
                }
            }

            Text {
                id: state

                anchors.top: caption.bottom
                anchors.topMargin: 8
                anchors.horizontalCenter: parent.horizontalCenter
                text: !Audio.ready ? "No audio device" : Audio.muted ? "Muted" : Math.round(Math.min(1, Audio.volume) * 100) + "%"
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Rectangle {
                id: track

                anchors.top: state.bottom
                anchors.topMargin: 8
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width - 24
                height: 14
                radius: 2
                color: "#ffffff"
                border.width: 1
                border.color: "#7f9db9"
                visible: Audio.ready

                Rectangle {
                    width: Math.max(0, Math.min(parent.width, parent.width * Audio.volume))
                    height: parent.height
                    color: Luna.blue
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => Audio.setVolume(mouse.x / width)
                    onPositionChanged: mouse => {
                        if (pressed)
                            Audio.setVolume(mouse.x / width);
                    }
                }
            }

            Rectangle {
                anchors.top: track.visible ? track.bottom : state.bottom
                anchors.topMargin: 8
                anchors.horizontalCenter: parent.horizontalCenter
                width: 88
                height: 22
                radius: 2
                color: "#f7f4ea"
                border.width: 1
                border.color: "#8d8a7b"
                visible: Audio.ready

                Text {
                    anchors.centerIn: parent
                    text: Audio.muted ? "Unmute" : "Mute"
                    color: Luna.ink
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: Audio.toggleMute()
                }
            }
        }
    }
}
