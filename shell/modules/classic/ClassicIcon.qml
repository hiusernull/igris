import QtQuick
import Quickshell

Image {
    property string icon: ""
    property string app: ""
    property int size: 16

    width: size
    height: size
    sourceSize: Qt.size(size, size)
    source: app ? Quickshell.iconPath(app, "application-x-executable") : icon ? "art/" + icon + ".svg" : ""
}
