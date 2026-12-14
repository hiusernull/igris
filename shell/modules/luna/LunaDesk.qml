import QtQuick
import QtCore as Core
import Quickshell.Io
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services

Variants {
    model: Theme.layout === "luna" ? Quickshell.screens : []

    PanelWindow {
        id: root

        required property ShellScreen modelData
        readonly property url folder: Core.StandardPaths.writableLocation(Core.StandardPaths.DesktopLocation)
        readonly property int cell: [56, 68, 92][Settings.desktopIconSize] ?? 68
        property int picked: -1
        property point spot: Qt.point(-1, -1)
        property string problem: ""
        readonly property var fixed: [
            { name: "My Documents", icon: "folder-documents", path: Luna.place("documents"), reveal: true },
            { name: "My Computer", icon: "computer", path: "/" },
            { name: "My Network Places", icon: "network-workgroup", page: "lunanet" },
            { name: "Recycle Bin", icon: "user-trash", path: "trash:///" }
        ]

        function openItem(item) {
            problem = "";
            if (item.page) {
                Panels.toggle(item.page);
                return;
            }
            opener.command = item.reveal ? ["igris", "reveal", item.path] : ["xdg-open", item.path];
            opener.running = true;
        }

        Process {
            id: opener

            onExited: code => {
                if (code !== 0)
                    root.problem = "Could not open this item.";
            }
        }

        screen: modelData
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "igris-desktop"
        WlrLayershell.layer: WlrLayer.Bottom

        Connections {
            target: Panels

            function onOpenChanged() {
                root.spot = Qt.point(-1, -1);
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                root.picked = -1;
                root.problem = "";
                root.spot = mouse.button === Qt.RightButton ? Qt.point(mouse.x, mouse.y) : Qt.point(-1, -1);
            }
        }

        Text {
            anchors.centerIn: parent
            visible: root.problem.length > 0
            text: root.problem
            color: "white"
            style: Text.Raised
            styleColor: "black"
            font.family: Luna.face
            font.pixelSize: Luna.text
        }

        FolderListModel {
            id: files

            folder: root.folder
            showDirsFirst: true
            showHidden: false
            sortField: FolderListModel.Name
        }

        GridView {
            id: icons

            x: 6
            y: 5
            width: root.width - 12
            height: root.height - Theme.size.bar - 20
            flow: GridView.FlowTopToBottom
            interactive: true
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            cellWidth: root.cell + 10
            cellHeight: root.cell + 12
            model: Settings.desktopIcons ? root.fixed.length + (files.folder.toString() === root.folder.toString() ? files.count : 0) : 0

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
                        implicitSize: Math.round(root.cell * 0.48)
                        asynchronous: true
                        source: Quickshell.iconPath(tile.own ? root.fixed[tile.index].icon : tile.dir ? "folder" : "text-x-generic", "text-x-generic")
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.min(parent.width, label.implicitWidth + 8)
                        height: label.implicitHeight + 4
                        color: tile.selected ? Luna.highlight : "transparent"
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
                    onDoubleClicked: mouse => {
                        if (mouse.button !== Qt.LeftButton)
                            return;
                        if (tile.own)
                            root.openItem(root.fixed[tile.index]);
                        else
                            root.openItem({ path: tile.path });
                    }
                }
            }
        }

        Rectangle {
            visible: root.spot.x >= 0
            z: 2
            x: Math.min(root.width - width - 4, Math.max(4, root.spot.x))
            y: Math.min(root.height - height - Theme.size.bar - 4, Math.max(4, root.spot.y))
            width: 176
            height: deskMenuCol.implicitHeight + 8
            color: "#ffffff"
            border.width: 1
            border.color: "#716f64"

            Column {
                id: deskMenuCol

                x: 3
                y: 4
                width: parent.width - 6
                spacing: 1

                Repeater {
                    model: (root.picked >= 0 ? [
                        { label: "Open", run: () => root.openItem(root.fixed[root.picked] ?? { path: files.get(root.picked - root.fixed.length, "filePath") }) }
                    ] : []).concat([
                        { label: "Open Desktop Folder", run: () => root.openItem({ path: Luna.path(Core.StandardPaths.DesktopLocation), reveal: true }) },
                        { label: "Open Terminal", run: () => Quickshell.execDetached(["igris", "open", "foot"]) },
                        { label: Settings.desktopIcons ? "Hide Desktop Icons" : "Show Desktop Icons", run: () => Settings.desktopIcons = !Settings.desktopIcons },
                        { label: "Control Panel", run: () => Panels.toggle("lunapanel") },
                        { label: "Properties", run: () => Panels.toggle("lunadisplay") }
                    ])

                    Rectangle {
                        id: dmRow

                        required property var modelData

                        width: parent.width
                        height: 24
                        color: dmHit.containsMouse ? Luna.highlight : "transparent"

                        Text {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: dmRow.modelData.label
                            color: dmHit.containsMouse ? "white" : "black"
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
