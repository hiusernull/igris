import QtQuick
import qs.components
import qs.services

Lens {
    id: root

    required property bool audio
    readonly property bool ready: audio ? Audio.ready : Brightness.available
    readonly property real level: !ready ? 0 : audio ? Audio.muted ? 0 : Math.min(1, Audio.volume) : Brightness.value

    function change(value) {
        const percent = Math.max(0, Math.min(1, value));
        if (audio)
            Audio.setVolume(percent);
        else
            Brightness.set(percent);
    }

    height: 62
    radius: 24

    LiquidLabel {
        x: 16
        y: 10
        text: root.audio ? "Sound" : "Display"
    }

    MouseArea {
        width: parent.width
        height: 24
        onClicked: root.audio ? Panels.toggle("audio") : Panels.settings("display")
    }

    Icon {
        x: 14
        y: 32
        size: 17
        name: root.audio ? (Audio.ready && Audio.muted ? "volume_off" : "volume_mute") : "light_mode"
        color: "white"
        fill: 1
        MouseArea {
            anchors.fill: parent
            anchors.margins: -4
            onClicked: {
                if (!root.ready)
                    root.audio ? Panels.toggle("audio") : Panels.settings("display");
                else if (root.audio)
                    Audio.toggleMute();
                else
                    Brightness.step(-0.05);
            }
        }
    }

    Rectangle {
        id: track
        x: 35
        y: 38
        width: root.width - x - (root.audio ? 76 : 37)
        height: 4
        radius: 2
        color: "#39ffffff"
        Rectangle {
            width: parent.width * root.level
            height: parent.height
            radius: 2
            color: "white"
        }
        MouseArea {
            width: parent.width
            height: 26
            anchors.verticalCenter: parent.verticalCenter
            onPressed: event => {
                if (root.ready)
                    root.change(event.x / width);
                else
                    root.audio ? Panels.toggle("audio") : Panels.settings("display");
            }
            onPositionChanged: event => {
                if (pressed && root.ready)
                    root.change(event.x / width);
            }
            onWheel: event => {
                if (root.ready)
                    root.change(root.level + Math.sign(event.angleDelta.y) * 0.05);
            }
        }
    }

    Icon {
        x: track.x + track.width + 5
        y: 30
        size: 20
        name: root.audio ? "volume_up" : "light_mode"
        color: "white"
        fill: 1
        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.ready)
                    root.change(root.level + 0.05);
                else
                    root.audio ? Panels.toggle("audio") : Panels.settings("display");
            }
        }
    }

    Rectangle {
        visible: root.audio
        anchors.right: parent.right
        anchors.rightMargin: 14
        y: 27
        width: 26
        height: 26
        radius: 13
        color: "#35ffffff"
        Icon {
            anchors.centerIn: parent
            name: "airplay"
            color: "white"
            size: 17
        }
        MouseArea {
            anchors.fill: parent
            onClicked: Panels.toggle("audio")
        }
    }
}
