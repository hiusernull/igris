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

        LunaBox {
            title: "Volume"
            boxWidth: 240
            boxHeight: 150
            task: true
            position: Panels.at

            Text {
                id: state

                anchors.top: parent.top
                anchors.topMargin: 4
                anchors.horizontalCenter: parent.horizontalCenter
                text: !Audio.ready ? "No audio device" : Audio.muted ? "Muted" : Math.round(Math.min(1, Audio.volume) * 100) + "%"
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            Rectangle {
                id: track

                anchors.top: state.bottom
                anchors.topMargin: 4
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

            Row {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: 6

                LunaButton {
                    enabled: Audio.ready
                    label: Audio.muted ? "Unmute" : "Mute"
                    onClicked: Audio.toggleMute()
                }

                LunaButton {
                    label: "Sound Settings"
                    onClicked: Panels.settings("sound")
                }
            }
        }
    }
}
