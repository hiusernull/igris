import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Variants {
    model: Theme.fluent ? Quickshell.screens : []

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
                icon: "computer.svg",
                path: home
            },
            {
                name: "Recycle Bin",
                icon: "bin.svg",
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
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.namespace: "igris-desktop"
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: menuOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        readonly property bool menuOpen: spot.x >= 0
        property string submenu: ""
        property int sortBy: FolderListModel.Name
        readonly property var selected: picked >= 0 ? icons.itemAtIndex(picked) : null

        function dismiss() {
            spot = Qt.point(-1, -1);
            submenu = "";
        }

        function terminal(path) {
            Quickshell.execDetached(["footclient", "--working-directory", path]);
        }

        function createFolder() {
            const base = folder + "/New folder";
            let path = base;
            for (let i = 2; files.indexOf("file://" + path) >= 0; ++i)
                path = base + " (" + i + ")";
            Quickshell.execDetached(["mkdir", "-p", path]);
        }

        Connections {
            target: Panels
            function onOpenChanged() {
                root.dismiss();
            }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            focus: root.menuOpen
            Keys.onEscapePressed: root.dismiss()
            onClicked: mouse => {
                root.picked = -1;
                root.submenu = "";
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
            sortField: root.sortBy
        }

        GridView {
            id: icons

            x: 4
            y: Theme.bottom ? 8 : Theme.size.bar + 8
            width: root.width - 8
            height: root.height - Theme.size.bar - 16
            flow: GridView.FlowTopToBottom
            interactive: false
            cellWidth: root.cell + 2
            cellHeight: root.cell + 10
            model: Settings.desktopIcons ? root.fixed.length + (root.present ? files.count : 0) : 0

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
                    implicitSize: root.cell * 0.49
                    asynchronous: true
                    source: tile.own || tile.dir ? Qt.resolvedUrl("../../assets/windows/" + (tile.own ? root.fixed[tile.index].icon : "folder.svg")) : Quickshell.iconPath(tile.name.endsWith(".desktop") ? "application-x-executable" : "text-x-generic", "text-x-generic")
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
                        root.submenu = "";
                        root.picked = tile.index;
                        root.spot = mouse.button === Qt.RightButton ? mapToItem(root.contentItem, mouse.x, mouse.y) : Qt.point(-1, -1);
                    }
                    onDoubleClicked: mouse => {
                        if (mouse.button !== Qt.LeftButton)
                            return;
                        root.picked = -1;
                        root.open(tile.path);
                    }
                }
            }
        }

        component Menu: Panel {
            id: card

            required property var items
            width: 238
            height: menu.implicitHeight + 8
            visible: root.menuOpen && items.length > 0

            Column {
                id: menu

                x: 4
                y: 4
                width: parent.width - 8

                Repeater {
                    model: card.visible ? card.items : []

                    Item {
                        id: row

                        required property var modelData
                        readonly property bool branch: !!modelData && !modelData[2]

                        width: menu.width
                        height: modelData ? 33 : 9

                        Rectangle {
                            visible: !row.modelData
                            anchors.centerIn: parent
                            width: parent.width - 12
                            height: 1
                            color: Theme.stroke
                        }

                        Entry {
                            visible: !!row.modelData
                            anchors.fill: parent
                            icon: row.modelData?.[0] ?? ""
                            title: row.modelData?.[1] ?? ""
                            onClicked: {
                                if (row.branch) {
                                    root.submenu = title;
                                } else {
                                    const run = row.modelData[2];
                                    root.dismiss();
                                    run();
                                }
                            }

                            Icon {
                                visible: row.branch
                                name: "chevron_right"
                                size: 14
                            }
                        }

                        HoverHandler {
                            onHoveredChanged: if (hovered && card === main && row.modelData)
                                root.submenu = row.branch ? row.modelData[1] : ""
                        }
                    }
                }
            }
        }

        Menu {
            id: main

            x: Math.max(4, Math.min(root.spot.x, root.width - width - 4))
            y: Math.max(Theme.bottom ? 4 : Theme.size.bar + 4, Math.min(root.spot.y, root.height - height - (Theme.bottom ? Theme.size.bar : 0) - 4))
            items: root.selected ? [
                ["open_in_new", "Open", () => root.open(root.selected.path)],
                ["terminal", "Open in Terminal", () => root.terminal(root.selected.dir ? root.selected.path.replace("trash:///", root.home) : root.folder)],
                ...(root.picked === 0 ? [["info", "Properties", () => Panels.settings("about")]] : root.picked === 1 ? [] : [["folder_open", "Open file location", () => root.open(root.folder)]])
            ] : [
                ["view_module", "View"], ["sort", "Sort by"],
                ["refresh", "Refresh", () => {
                    probe.folder = "";
                    probe.folder = "file://" + root.home;
                    files.folder = "";
                    files.folder = Qt.binding(() => root.present ? "file://" + root.folder : "");
                }],
                null,
                ["create_new_folder", "New folder", () => root.createFolder()],
                null,
                ["desktop_windows", "Display settings", () => Panels.settings("display")],
                ["palette", "Personalize", () => Panels.settings("personalization")],
                null,
                ["terminal", "Open in Terminal", () => root.terminal(root.present ? root.folder : root.home)]
            ]
        }

        Menu {
            width: 210
            x: main.x + main.width + width + 6 < root.width ? main.x + main.width - 1 : main.x - width + 1
            y: main.y + (root.submenu === "Sort by" ? 33 : 0)
            items: root.submenu === "View" ? [
                ...["Small icons", "Medium icons", "Large icons"].map((label, i) => [Settings.desktopIconSize === i ? "check" : "", label, () => Settings.desktopIconSize = i]).reverse(),
                null,
                [Settings.desktopIcons ? "check" : "", "Show desktop icons", () => Settings.desktopIcons = !Settings.desktopIcons]
            ] : root.submenu === "Sort by" ? [
                ["Name", FolderListModel.Name], ["Size", FolderListModel.Size], ["Date modified", FolderListModel.Time]
            ].map(pair => [root.sortBy === pair[1] ? "check" : "", pair[0], () => root.sortBy = pair[1]]) : []
        }
    }
}
