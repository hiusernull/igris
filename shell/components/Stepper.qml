import QtQuick
import qs.theme

Row {
    id: root

    property int value: 0
    property int from: 0
    property int to: 100
    property int step: 1
    property string suffix: ""
    property string zero: ""

    signal moved(int value)

    spacing: 4

    Button {
        icon: "remove"
        iconSize: 16
        implicitWidth: 28
        implicitHeight: 28
        enabled: root.value > root.from
        opacity: enabled ? 1 : 0.4
        onClicked: root.moved(Math.max(root.from, root.value - root.step))
    }

    Label {
        width: Theme.mac ? Math.max(64, implicitWidth + 4) : 64
        height: 28
        horizontalAlignment: Text.AlignHCenter
        text: root.value === 0 && root.zero ? root.zero : root.value + root.suffix
        font.family: Theme.font.mono
    }

    Button {
        icon: "add"
        iconSize: 16
        implicitWidth: 28
        implicitHeight: 28
        enabled: root.value < root.to
        opacity: enabled ? 1 : 0.4
        onClicked: root.moved(Math.min(root.to, root.value + root.step))
    }
}
