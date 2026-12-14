import QtQuick
import qs.theme
import qs.modules.classic as Classic

Item {
    id: face

    property bool down: false
    property bool hot: false
    property bool marked: false
    property bool field: false

    anchors.fill: parent

    Classic.Bevel {
        anchors.fill: parent
        visible: Theme.classic
        sunken: face.down || face.field
        face: parent.field ? "#ffffff" : "#d4d0c8"
    }

    Rectangle {
        anchors.fill: parent
        visible: Theme.luna
        radius: face.field ? 0 : 3
        border.color: face.field ? "#7f9db9" : "#003c74"
        gradient: Gradient {
            GradientStop { position: 0; color: face.down ? "#c8c5b5" : "#ffffff" }
            GradientStop { position: 0.73; color: face.field ? "#ffffff" : face.down ? "#edead9" : "#f5f4ee" }
            GradientStop { position: 1; color: face.field ? "#ffffff" : face.down ? "#ffffff" : "#dedbd0" }
        }
        Rectangle {
            visible: !face.field && (face.hot || face.marked)
            anchors.fill: parent
            anchors.margins: 1
            radius: 2
            color: "transparent"
            border.width: 2
            border.color: face.hot ? "#f1b553" : "#7ab3f0"
        }
    }

    Rectangle {
        anchors.fill: parent
        anchors.margins: -1
        visible: face.marked && (Theme.classic || face.field)
        border.color: Theme.c.onSurface
        color: "transparent"
    }
}
