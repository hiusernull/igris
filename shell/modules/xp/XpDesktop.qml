import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import "../../lib/xp.js" as Xp

Variants {
    model: Theme.layout === "xp" && Settings.desktopIcons ? Quickshell.screens : []

    PanelWindow {
        id: root

        required property ShellScreen modelData
        readonly property var pal: Xp.palette(Theme.mode, Settings.contrast, Theme.c)
        readonly property string home: Quickshell.env("HOME")
        readonly property string folder: home + "/Desktop"
        readonly property int cell: [64, 78, 96][Settings.desktopIconSize] ?? 78
        property int picked: -1
        property point spot: Qt.point(-1, -1)
        property bool present: false
        readonly property var fixed: [
            { name: "My Documents", icon: "folder-documents", path: home + "/Documents", reveal: true },
            { name: "My Computer", icon: "computer", path: home, reveal: true },
            { name: "My Network Places", icon: "network-workgroup", settings: "network" },
            { name: "Recycle Bin", icon: "user-trash", path: "trash:///" }
        ]

        function openItem(item) {
            if (item.settings)
                Panels.settings(item.settings);
            else if (item.reveal)
                Quickshell.execDetached(["igris", "reveal", item.path]);
            else
                Quickshell.execDetached(["xdg-open", item.path]);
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

            x: 6
            y: Theme.bottom ? 10 : Theme.size.bar + 10
            width: root.width - 12
            height: root.height - Theme.size.bar - 20
            flow: GridView.FlowTopToBottom
            interactive: false
            cellWidth: root.cell + 14
            cellHeight: root.cell + 32
            model: root.fixed.length + (root.present ? files.count : 0)

            delegate: Item {
                id: tile

                required property int index
                readonly property bool own: index < root.fixed.length
                readonly property int at: index - root.fixed.length
                readonly property string name: own ? root.fixed[index].name : files.get(at, "fileName")
                readonly property string path: own ? (root.fixed[index].path ?? "") : files.get(at, "filePath")
                readonly property bool dir: own || files.get(at, "fileIsDir")
                readonly property bool selected: root.picked === index

                width: icons.cellWidth
                height: icons.cellHeight

                Column {
                    anchors.centerIn: parent
                    width: parent.width - 8
                    spacing: 4

                    IconImage {
                        anchors.horizontalCenter: parent.horizontalCenter
                        implicitSize: root.cell * 0.56
                        asynchronous: true
                        source: Quickshell.iconPath(tile.own ? root.fixed[tile.index].icon : tile.dir ? "folder" : "text-x-generic", "text-x-generic")
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, label.implicitWidth + 8)
                        height: label.implicitHeight + 4
                        color: tile.selected ? root.pal.selectBg : "transparent"
                        border.width: tile.selected ? 1 : 0
                        border.color: Qt.rgba(1, 1, 1, 0.5)

                        Text {
                            id: label

                            anchors.centerIn: parent
                            width: Math.min(parent.parent.width - 6, implicitWidth)
                            horizontalAlignment: Text.AlignHCenter
                            text: tile.name
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                            color: "#ffffff"
                            font.family: Theme.font.sans
                            font.pixelSize: Math.round(11 * Theme.font.zoom)
                            style: tile.selected ? Text.Normal : Text.Raised
                            styleColor: Qt.rgba(0, 0, 0, 0.85)
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        root.picked = tile.index;
                        root.spot = mouse.button === Qt.RightButton ? mapToItem(root.contentItem, mouse.x, mouse.y) : Qt.point(-1, -1);
                    }
                    onDoubleClicked: {
                        if (tile.own)
                            root.openItem(root.fixed[tile.index]);
                        else
                            Quickshell.execDetached(["xdg-open", tile.path]);
                    }
                }
            }
        }

        Rectangle {
            visible: root.spot.x >= 0
            x: Math.min(root.width - width - 4, Math.max(4, root.spot.x))
            y: Math.min(root.height - height - Theme.size.bar - 4, Math.max(4, root.spot.y))
            width: 176
            height: deskMenuCol.implicitHeight + 8
            color: root.pal.menuBg
            border.width: 1
            border.color: root.pal.menuBorder

            Column {
                id: deskMenuCol

                x: 3
                y: 4
                width: parent.width - 6
                spacing: 1

                Repeater {
                    model: [
                        { label: "Open Terminal", run: () => Quickshell.execDetached(["igris", "open", "foot"]) },
                        { label: "My Computer", run: () => Quickshell.execDetached(["igris", "reveal", root.home]) },
                        { label: "Hide Desktop Icons", run: () => Settings.desktopIcons = false },
                        { label: "Control Panel", run: () => Panels.settings("home") },
                        { label: "Properties", run: () => Panels.settings("personalization") }
                    ]

                    Rectangle {
                        id: dmRow

                        required property var modelData

                        width: parent.width
                        height: 24
                        color: dmHit.containsMouse ? root.pal.selectBg : "transparent"

                        Text {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: dmRow.modelData.label
                            color: dmHit.containsMouse ? root.pal.selectText : root.pal.leftText
                            font.family: Theme.font.sans
                            font.pixelSize: Math.round(12 * Theme.font.zoom)
                        }

                        MouseArea {
                            id: dmHit

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.spot = Qt.point(-1, -1);
                                dmRow.modelData.run();
                            }
                        }
                    }
                }
            }
        }
    }
}
