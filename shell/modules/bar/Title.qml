import QtQuick
import Quickshell.Wayland
import qs.theme
import qs.components

Item {
    id: root

    readonly property var toplevel: ToplevelManager.activeToplevel
    readonly property string title: toplevel?.activated ? toplevel.title || toplevel.appId : ""

    property bool allowed: true

    implicitWidth: title ? Math.min(label.implicitWidth, 320) + 12 : 0
    implicitHeight: 22
    visible: allowed && title !== ""

    Label {
        id: label

        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, 320)
        text: root.title
        color: Theme.c.onSurfaceVariant
        font.pixelSize: Theme.font.small
    }
}
