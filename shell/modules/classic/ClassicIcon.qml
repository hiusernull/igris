import QtQuick
import Quickshell

Image {
    property string icon: ""
    property string app: ""
    property int size: 16

    readonly property string localIcon: {
        if (!app)
            return icon;
        if (["foot", "footclient", "foot-server"].includes(app))
            return "terminal";
        if (["pcmanfm-qt", "system-file-manager"].includes(app))
            return "folder";
        return "";
    }
    readonly property bool compact: size === 16 && ["folder", "desktop", "computer", "flag", "terminal", "control"].includes(localIcon)

    width: size
    height: size
    sourceSize: Qt.size(size, size)
    smooth: !compact
    source: localIcon ? "art/" + localIcon + (compact ? "-small" : "") + ".svg" : app ? Quickshell.iconPath(app, "application-x-executable") : ""
}
