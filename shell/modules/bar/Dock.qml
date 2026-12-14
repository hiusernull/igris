import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import qs.modules.macos

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var items: {
        const list = [
            { name: "Home", glyph: "folder_open", color: "#1286f7", run: () => Mac.reveal(Settings.home) },
            { name: "Applications", glyph: "apps", color: "#7960f5", run: () => Panels.toggle("apps") }
        ];
        const apps = DesktopEntries.applications.values;
        for (const id of Mac.favorites) {
            const entry = apps.find(e => e.id === id);
            if (entry)
                list.push({ name: entry.name, entry, pinned: true });
        }
        for (const win of ToplevelManager.toplevels.values) {
            const entry = DesktopEntries.heuristicLookup(win.appId);
            if (!list.some(i => entry ? i.entry?.id === entry.id : i.appId === win.appId))
                list.push({ name: entry?.name || win.appId || win.title, entry, appId: win.appId });
        }
        list.push(
            { name: "System Settings", glyph: "settings", color: "#677486", run: () => Panels.toggle("preferences") },
            { name: "Downloads", glyph: "download", color: "#2985cf", run: () => Mac.reveal(Settings.home + "/Downloads") },
            { name: "Trash", glyph: "delete_outline", color: "#79828e", run: () => Mac.reveal("trash:///") }
        );
        return list;
    }
    readonly property int cell: Math.min(56, Math.floor((width - 56) / items.length))

    function open(item, group) {
        if (item.run)
            item.run();
        else if (group.length)
            Windows.raise(group[(group.findIndex(t => t.activated) + 1) % group.length]);
        else
            Search.launch(item.entry);
    }

    function options(item, group, tile) {
        const entry = item.entry;
        const rows = group.map(t => [t.title || t.appId, () => Windows.raise(t), t.activated ? "✓" : ""]);
        if (group.length)
            rows.push([]);
        if (item.run)
            rows.push(["Open " + item.name, item.run]);
        if (entry) {
            rows.push(["Open " + item.name, () => Search.launch(entry)]);
            rows.push(item.pinned ? ["Remove from Dock", () => Mac.favorites = Mac.favorites.filter(id => id !== entry.id)]
                : ["Keep in Dock", () => Mac.favorites = [...Mac.favorites, entry.id]]);
        }
        rows.push(["Magnification", () => Mac.magnify = !Mac.magnify, Mac.magnify ? "✓" : ""]);
        if (group.length)
            rows.push([], [group.length > 1 ? "Close All Windows" : "Close Window", () => group.forEach(t => t?.close())]);
        Mac.menu(item.name, rows, tile, screen, true);
    }

    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: 140
    exclusiveZone: dock.height + 16
    color: "transparent"
    mask: Region { item: dock }
    WlrLayershell.namespace: "igris-dock"
    WlrLayershell.layer: WlrLayer.Top

    Glass {
        id: dock

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 9
        width: row.width + 18
        height: root.cell + 12
        radius: height * 0.37
        tint: 0.67

        Row {
            id: row
            anchors.centerIn: parent

            Repeater {
                model: root.items

                Item {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property var group: modelData.run ? [] : Windows.group(modelData)
                    readonly property bool divider: index === root.items.length - 2
                    readonly property bool over: hit.containsMouse && Panels.open !== "macmenu"
                    width: root.cell + (divider ? 13 : 0)
                    height: dock.height
                    z: over ? 2 : 0

                    Rectangle {
                        visible: tile.divider
                        x: 6
                        y: 11
                        width: 1
                        height: parent.height - 22
                        color: Theme.alpha(Theme.c.onSurface, 0.24)
                    }

                    Item {
                        id: icon
                        anchors.right: parent.right
                        anchors.rightMargin: (root.cell - width) / 2
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: hit.pressed ? 8 : 12
                        width: Math.round(root.cell * 0.83)
                        height: width
                        transformOrigin: Item.Bottom
                        scale: hit.pressed ? 0.95 : tile.over && Mac.magnify ? 1.36 : 1

                        Behavior on scale {
                            NumberAnimation { duration: Theme.anim.fast; easing.type: Easing.OutCubic }
                        }

                        Rectangle {
                            visible: !!tile.modelData.run
                            anchors.fill: parent
                            radius: width * 0.25
                            border.color: "#66ffffff"
                            gradient: Gradient {
                                GradientStop { position: 0; color: Qt.lighter(tile.modelData.color ?? "#808080", 1.42) }
                                GradientStop { position: 1; color: tile.modelData.color ?? "#808080" }
                            }

                            Icon {
                                anchors.centerIn: parent
                                size: Math.round(parent.width * 0.75)
                                name: tile.modelData.glyph ?? ""
                                color: "white"
                                fill: 1
                            }
                        }

                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: Math.round(icon.width * 1.1)
                            source: tile.modelData.run ? "" : Quickshell.iconPath(tile.modelData.entry?.icon || tile.modelData.appId, "application-x-executable")
                        }
                    }

                    Rectangle {
                        visible: tile.group.length > 0
                        anchors.horizontalCenter: icon.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        width: 5
                        height: 5
                        radius: 3
                        color: Theme.c.onSurface
                    }

                    Rectangle {
                        visible: tile.over
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: icon.height * icon.scale + 22
                        x: Math.max(-dock.x - tile.x, Math.min(icon.x + (icon.width - width) / 2, root.width - dock.x - tile.x - width - 12))
                        width: Math.min(caption.implicitWidth + 24, 248)
                        height: 30
                        radius: 14
                        color: Theme.c.surfaceContainerHigh
                        border.color: Theme.stroke
                        Label {
                            id: caption
                            anchors.centerIn: parent
                            width: parent.width - 20
                            horizontalAlignment: Text.AlignHCenter
                            text: tile.modelData.name
                            textFormat: Text.PlainText
                        }
                    }

                    MouseArea {
                        id: hit
                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.RightButton)
                                root.options(tile.modelData, tile.group, tile);
                            else
                                root.open(tile.modelData, tile.group);
                        }
                    }
                }
            }
        }
    }
}
