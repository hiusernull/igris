import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.theme

PanelWindow {
    id: desktop
    required property ShellScreen modelData
    required property var controller
    property int picked: -1
    readonly property string folder: Places.home + "/Desktop"
    readonly property var icons: [
        {name: "My Documents", icon: "documents", run: () => Quickshell.execDetached(["igris", "reveal", Places.home + "/Documents"])},
        {name: "My Computer", icon: "computer", run: () => Places.open("explorer")},
        {name: "My Network Places", icon: "network", run: () => Panels.settings("network")},
        {name: "Recycle Bin", icon: "trash", run: () => Quickshell.execDetached(["xdg-open", "trash:///"])},
        {name: "Control Panel", icon: "control", run: () => Panels.open = "preferences"}
    ]

    screen: modelData
    anchors { top: true; left: true; right: true; bottom: true }
    color: Theme.wallpaper && !Settings.classicSolid ? "transparent" : "#008080"
    WlrLayershell.namespace: "igris-classic-desktop"
    WlrLayershell.layer: WlrLayer.Bottom

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            desktop.picked = -1;
            if (mouse.button === Qt.RightButton)
                desktop.controller.context(mouse.x, mouse.y, [
                    {name: Settings.classicIcons ? "Hide Desktop Icons" : "Show Desktop Icons", run: () => Settings.classicIcons = !Settings.classicIcons},
                    {name: "Open Desktop Folder", run: () => Quickshell.execDetached(["igris", "reveal", desktop.folder])},
                    {name: "Display Settings", divider: true, run: () => Panels.settings("display")},
                    {name: "Properties", run: () => Panels.open = "classicDisplay"}
                ]);
        }
    }

    FolderListModel {
        id: home
        folder: "file://" + Places.home
        showFiles: false
        property bool present: false
        onCountChanged: present = indexOf("file://" + desktop.folder) >= 0
        onStatusChanged: present = indexOf("file://" + desktop.folder) >= 0
    }

    FolderListModel {
        id: files
        folder: home.present ? "file://" + desktop.folder : ""
        showDirsFirst: true
        showHidden: false
        sortField: FolderListModel.Name
    }

    GridView {
        id: grid
        anchors.fill: parent
        anchors.topMargin: 4
        cellWidth: 82
        cellHeight: 75
        flow: GridView.FlowTopToBottom
        interactive: contentWidth > width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        anchors.bottomMargin: Theme.size.bar
        model: Settings.classicIcons ? desktop.icons.length + (home.present ? files.count : 0) : 0

        delegate: Item {
            id: tile
            required property int index
            readonly property int file: index - desktop.icons.length
            readonly property var entry: file < 0 ? desktop.icons[index] : {
                name: files.get(file, "fileName"),
                icon: files.get(file, "fileIsDir") ? "folder" : "document",
                run: () => Quickshell.execDetached(["xdg-open", files.get(file, "filePath")])
            }
            width: grid.cellWidth
            height: 68
            ClassicIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                size: 32
                icon: tile.entry.icon
                opacity: tile.index === desktop.picked ? 0.65 : 1
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 36
                width: Math.min(tile.width - 4, name.implicitWidth + 5)
                height: name.height + 2
                color: desktop.picked === tile.index ? "#0a246a" : "#008080"
                ClassicText {
                    id: name
                    anchors.centerIn: parent
                    width: parent.width - 4
                    text: tile.entry.name
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => {
                    desktop.picked = tile.index;
                    if (mouse.button === Qt.RightButton) {
                        const spot = mapToItem(desktop.contentItem, mouse.x, mouse.y);
                        const commands = [{name: "Open", run: tile.entry.run}];
                        if (tile.file >= 0)
                            commands.push({name: "Open Containing Folder", run: () => Quickshell.execDetached(["xdg-open", desktop.folder])});
                        else if (tile.entry.icon === "computer")
                            commands.push({name: "Properties", divider: true, run: () => Panels.settings("about")});
                        desktop.controller.context(spot.x, spot.y, commands);
                    }
                }
                onDoubleClicked: mouse => {
                    if (mouse.button === Qt.LeftButton) {
                        desktop.picked = -1;
                        tile.entry.run();
                    }
                }
            }
        }
    }
}
