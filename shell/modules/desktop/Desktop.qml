import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Variants {
    model: Theme.fluent && Settings.desktopIcons ? Quickshell.screens : []

    PanelWindow {
        id: root

        required property ShellScreen modelData
        readonly property string home: Quickshell.env("HOME")
        readonly property string folder: home + "/Desktop"
        readonly property int cell: [64, 84, 104][Settings.desktopIconSize] ?? 84
        property int picked: -1
        property point spot: Qt.point(-1, -1)
        readonly property var fixed: [
            {
                name: "This PC",
                icon: "computer",
                path: home
            },
            {
                name: "Recycle Bin",
                icon: "user-trash",
                path: "trash:///"
            }
        ]

        function open(path) {
            Quickshell.execDetached(["xdg-open", path]);
        }

        screen: modelData
        anchors {
            top: true
            bottom: true
            left: true
        }
        implicitWidth: 280
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "igris-desktop"
        WlrLayershell.layer: WlrLayer.Bottom
        mask: Region {
            item: spot.x >= 0 ? whole : strip
        }

        Item {
            id: whole

            anchors.fill: parent
        }

        Item {
            id: strip

            width: Math.ceil(icons.count / Math.max(1, Math.floor(icons.height / icons.cellHeight))) * icons.cellWidth + 8
            height: parent.height
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                root.picked = -1;
                root.spot = mouse.button === Qt.RightButton ? Qt.point(mouse.x, mouse.y) : Qt.point(-1, -1);
            }
        }

        property bool present: false

        FolderListModel {
            id: probe

            folder: "file://" + root.home
            showFiles: false
            onCountChanged: root.present = indexOf("file://" + root.folder) >= 0
            onStatusChanged: root.present = indexOf("file://" + root.folder) >= 0
        }

        FolderListModel {
            id: files

            folder: root.present ? "file://" + root.folder : ""
            showDirsFirst: true
            showHidden: false
            sortField: FolderListModel.Name
        }

        GridView {
            id: icons

            x: 4
            y: 8
            width: root.width - 8
            height: root.height - Theme.size.bar - 16
            flow: GridView.FlowTopToBottom
            interactive: false
            cellWidth: root.cell + 12
            cellHeight: root.cell + 34
            model: root.fixed.length + (root.present ? files.count : 0)

            delegate: Item {
                id: tile

                required property int index
                readonly property bool own: index < root.fixed.length
                readonly property int at: index - root.fixed.length
                readonly property string name: own ? root.fixed[index].name : files.get(at, "fileName")
                readonly property string path: own ? root.fixed[index].path : files.get(at, "filePath")
                readonly property bool dir: own || files.get(at, "fileIsDir")

                width: icons.cellWidth
                height: icons.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: Theme.size.control
                    color: root.picked === tile.index ? Theme.alpha(Theme.c.primary, 0.3) : hit.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                    border.width: root.picked === tile.index ? 1 : 0
                    border.color: Theme.alpha(Theme.c.primary, 0.6)
                }

                IconImage {
                    id: art

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 6
                    implicitSize: root.cell * 0.55
                    asynchronous: true
                    source: Quickshell.iconPath(tile.own ? root.fixed[tile.index].icon : tile.dir ? "folder" : tile.name.endsWith(".desktop") ? "application-x-executable" : "text-x-generic", "text-x-generic")
                }

                Text {
                    anchors.top: art.bottom
                    anchors.topMargin: 4
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 8
                    horizontalAlignment: Text.AlignHCenter
                    wrapMode: Text.Wrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    text: tile.name
                    color: "#ffffff"
                    style: Text.Raised
                    styleColor: Qt.rgba(0, 0, 0, 0.6)
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.small + 1
                }

                MouseArea {
                    id: hit

                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        root.picked = tile.index;
                        root.spot = mouse.button === Qt.RightButton ? mapToItem(root.contentItem, mouse.x, mouse.y) : Qt.point(-1, -1);
                    }
                    onDoubleClicked: {
                        root.picked = -1;
                        root.open(tile.path);
                    }
                }
            }
        }

        Panel {
            visible: root.spot.x >= 0
            x: Math.min(root.spot.x, root.width - width - 4)
            y: Math.min(root.spot.y, root.height - height - Theme.size.bar - 4)
            width: 240
            height: menu.implicitHeight + 8

            Column {
                id: menu

                x: 4
                y: 4
                width: parent.width - 8

                Repeater {
                    model: root.picked >= 0 ? [["open_in_new", "Open", () => root.open(icons.itemAtIndex(root.picked).path)], ["terminal", "Open in Terminal", () => Quickshell.execDetached(["footclient", "--working-directory", icons.itemAtIndex(root.picked).dir ? icons.itemAtIndex(root.picked).path.replace("trash:///", root.home) : root.folder])]] : [["view_module", ["Small icons", "Medium icons", "Large icons"][(Settings.desktopIconSize + 1) % 3], () => Settings.desktopIconSize = (Settings.desktopIconSize + 1) % 3], ["refresh", "Refresh", () => {
                                    probe.folder = "";
                                    probe.folder = "file://" + root.home;
                                }], ["create_new_folder", "New folder", () => Quickshell.execDetached(["mkdir", "-p", root.folder + "/New folder"])], ["terminal", "Open in Terminal", () => Quickshell.execDetached(["footclient", "--working-directory", root.home])], ["monitor", "Display settings", () => Panels.settings("display")], ["palette", "Personalize", () => Panels.settings("personalization")]]

                    Entry {
                        required property var modelData

                        width: menu.width
                        implicitHeight: 32
                        icon: modelData[0]
                        title: modelData[1]
                        onClicked: {
                            root.spot = Qt.point(-1, -1);
                            modelData[2]();
                        }
                    }
                }
            }
        }
    }
}
