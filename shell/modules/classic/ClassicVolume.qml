import QtQuick
import qs.services

ClassicDialog {
    title: "Volume"
    icon: "sound"
    lower: true
    alignRight: true
    frameWidth: 140
    frameHeight: 222
    Keys.onUpPressed: Audio.step(0.05)
    Keys.onDownPressed: Audio.step(-0.05)
    Keys.onSpacePressed: Audio.toggleMute()

    ClassicText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 8
        text: Audio.ready ? Math.round(Audio.volume * 100) + "%" : "No output device"
    }
    Item {
        x: 49
        y: 35
        height: 82
        width: 36

        Bevel { x: 15; width: 5; height: parent.height; sunken: true }
        Repeater {
            model: 11
            Rectangle {
                required property int index
                width: index % 5 ? 4 : 8
                height: 1
                x: 30
                y: Math.round(index * parent.height / 10)
                color: "black"
            }
        }
        Bevel {
            x: 6
            width: 23
            height: 11
            y: Math.round((1 - Math.min(1, Audio.volume)) * parent.height) - 5
        }
        MouseArea {
            anchors.fill: parent
            enabled: Audio.ready
            onPressed: mouse => Audio.setVolume(1 - mouse.y / height)
            onPositionChanged: mouse => Audio.setVolume(Math.min(1, 1 - mouse.y / height))
            onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
        }
    }
    ClassicButton {
        y: 134
        anchors.horizontalCenter: parent.horizontalCenter
        text: Audio.muted ? "Unmute" : "Mute"
        enabled: Audio.ready
        onClicked: Audio.toggleMute()
    }
    ClassicButton {
        y: 163
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Advanced..."
        width: 91
        onClicked: Panels.open = "audio"
    }
}
