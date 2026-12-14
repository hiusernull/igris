import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "walls"
    dim: !Theme.mac

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property string folder: Settings.wallpapers
            readonly property var bundled: Theme.fluent ? ["folds", "hills"] : Theme.layout === "luna" ? ["hills", "folds"] : []

            function bundledPath(name) {
                const url = Qt.resolvedUrl("../../assets/windows/" + name + ".jpg").toString();
                return url.startsWith("file:") ? decodeURIComponent(url.slice(7)) : Settings.home + "/.config/quickshell/igris/assets/windows/" + name + ".jpg";
            }

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.mac ? 92 : 0
            width: Math.min(parent.width, 1000)
            height: Theme.mac ? Math.min(parent.height - 96, 262) : 300
            focus: true

            Label {
                id: title

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: Theme.size.pad
                width: parent.width - commands.width - 40
                text: Theme.mac || grid.count > 0 ? "Wallpapers" : "No images in " + panel.folder
                font.weight: Font.DemiBold
            }

            Row {
                id: commands
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: Theme.size.pad - 6
                spacing: 4

                Button {
                    icon: "shuffle"
                    text: "Random"
                    enabled: grid.count > 1
                    opacity: enabled ? 1 : 0.4
                    onClicked: {
                        const index = (Math.max(0, grid.currentIndex) + 1 + Math.floor(Math.random() * (grid.count - 1))) % grid.count;
                        grid.currentIndex = index;
                        grid.apply(index);
                    }
                }

                Button {
                    icon: "gradient"
                    text: "Gradient"
                    onClicked: Quickshell.execDetached(["igris", "gradient"])
                }

                Button {
                    icon: "folder_open"
                    onClicked: {
                        Panels.close();
                        Quickshell.execDetached(["igris", "reveal", panel.folder]);
                    }
                }
            }

            Button {
                visible: Theme.mac && files.count <= 0
                anchors.centerIn: parent
                text: "Open Wallpaper Settings…"
                icon: "wallpaper"
                onClicked: Panels.settings("personalization")
                z: 1
            }

            GridView {
                id: grid

                anchors.top: title.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                flow: GridView.FlowTopToBottom
                cellWidth: 232
                cellHeight: height
                clip: true
                focus: true
                keyNavigationWraps: true
                boundsBehavior: Flickable.StopAtBounds
                cacheBuffer: 0
                model: panel.bundled.length + files.count

                function pathAt(at) {
                    return at < panel.bundled.length ? panel.bundledPath(panel.bundled[at]) : files.get(at - panel.bundled.length, "filePath");
                }

                function apply(at) {
                    if (at >= 0 && at < count)
                        Quickshell.execDetached(["igris", "wall", pathAt(at)]);
                }

                FolderListModel {
                    id: files

                    folder: "file://" + panel.folder
                    nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
                    showDirs: false
                    sortField: FolderListModel.Name
                }
                Keys.onReturnPressed: apply(currentIndex)

                delegate: Item {
                    id: cell

                    readonly property string filePath: grid.pathAt(index)
                    required property int index
                    readonly property bool active: Theme.wallpaper === filePath


                    width: grid.cellWidth
                    height: grid.cellHeight

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 6
                        radius: Theme.size.radius
                        color: Theme.c.surfaceContainerHigh
                        border.width: cell.active || grid.currentIndex === cell.index ? 3 : 0
                        border.color: Theme.mac && (cell.active || grid.currentIndex === cell.index) ? Theme.macAccent : cell.active ? Theme.c.primary : Theme.c.outline

                        Image {
                            anchors.margins: 5
                            clip: true
                            anchors.fill: parent
                            source: "file://" + cell.filePath
                            sourceSize: Qt.size(440, 440)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: grid.currentIndex = cell.index
                        onClicked: grid.apply(cell.index)
                    }
                }
            }
        }
    }
}
