import QtQuick

Rectangle {
    id: edge
    property bool sunken: false
    property bool thin: false
    property color face: "#d4d0c8"

    color: sunken ? "white" : thin ? "#808080" : "#404040"
    Rectangle {
        anchors.fill: parent
        anchors.rightMargin: 1
        anchors.bottomMargin: 1
        color: edge.sunken ? "#808080" : "white"
    }
    Rectangle {
        visible: !edge.thin
        anchors.fill: parent
        anchors.margins: 1
        color: edge.sunken ? "#d4d0c8" : "#808080"
        Rectangle {
            anchors.fill: parent
            anchors.rightMargin: 1
            anchors.bottomMargin: 1
            color: edge.sunken ? "#404040" : "#d4d0c8"
        }
    }
    Rectangle {
        anchors.fill: parent
        anchors.margins: edge.thin ? 1 : 2
        color: edge.face
    }
}
