import QtQuick
import qs.components

Rectangle {
    id: root

    required property string action
    property int size: 35
    readonly property color tint: action === "turnoff" ? "#dc3914" : action === "restart" ? "#4da02d" : "#e8a11e"
    width: size
    height: size
    radius: 4
    border.color: "white"
    gradient: Gradient {
        GradientStop { position: 0; color: Qt.lighter(root.tint, 1.45) }
        GradientStop { position: 0.48; color: root.tint }
        GradientStop { position: 1; color: Qt.darker(root.tint, 1.15) }
    }

    Icon {
        anchors.centerIn: parent
        size: root.size * 0.76
        name: root.action === "turnoff" ? "power_settings_new" : root.action === "restart" ? "refresh" : root.action === "logoff" ? "vpn_key" : "bedtime"
        color: "white"
    }
}
