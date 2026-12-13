import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "jump"

    content: FocusScope {
        id: scope

        readonly property var item: Panels.target
        readonly property var list: item ? ToplevelManager.toplevels.values.filter(t => {
            const entry = DesktopEntries.heuristicLookup(t.appId);
            return item.entry && entry ? entry.id === item.entry.id : t.appId === item.appId;
        }) : []
        readonly property bool pinned: item?.entry ? Settings.taskbar.includes(item.entry.id) : false

        focus: true

        Panel {
            x: Math.max(0, Math.min(parent.width - width, Panels.at - width / 2))
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: 260
            height: column.implicitHeight + 16

            Column {
                id: column

                x: 6
                y: 8
                width: parent.width - 12
                spacing: 2

                Entry {
                    visible: scope.item?.entry !== undefined && scope.item?.entry !== null
                    width: parent.width
                    implicitHeight: 40
                    icon: "open_in_new"
                    title: scope.item?.entry?.name ?? ""
                    onClicked: {
                        Panels.close();
                        Launches.record(scope.item.entry.id);
                        scope.item.entry.execute();
                    }
                }

                Entry {
                    visible: scope.item?.entry !== undefined && scope.item?.entry !== null
                    width: parent.width
                    implicitHeight: 40
                    icon: "keep"
                    title: scope.pinned ? "Unpin from taskbar" : "Pin to taskbar"
                    onClicked: {
                        const id = scope.item.entry.id;
                        Settings.taskbar = scope.pinned ? Settings.taskbar.filter(p => p !== id) : Settings.taskbar.concat([id]);
                        Panels.close();
                    }
                }

                Entry {
                    visible: scope.list.length > 0
                    width: parent.width
                    implicitHeight: 40
                    icon: "close"
                    title: scope.list.length > 1 ? "Close all windows" : "Close window"
                    onClicked: {
                        for (const t of scope.list)
                            t.close();
                        Panels.close();
                    }
                }
            }
        }
    }
}
