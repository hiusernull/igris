import QtQuick
import Quickshell
import Quickshell.Io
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
        readonly property var tasks: item?.entry?.actions ?? []
        property var files: []

        function launch(path) {
            const entry = item.entry;
            Panels.close();
            Launches.record(entry.id);
            if (entry.command.length > 0)
                Quickshell.execDetached(entry.command.concat([path]));
            else
                Qt.openUrlExternally("file://" + path);
        }

        onItemChanged: {
            files = [];
            if (item?.entry) {
                recent.command = ["igris", "jump", item.entry.id];
                recent.running = true;
            }
        }
        Component.onCompleted: itemChanged()

        Process {
            id: recent

            stdout: StdioCollector {
                onStreamFinished: scope.files = text.split("\n").filter(l => l.includes("\t")).map(l => l.split("\t")[1])
            }
        }

        focus: true

        Panel {
            x: Math.max(0, Math.min(parent.width - width, Panels.at - width / 2))
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: 300
            height: column.implicitHeight + 16

            Column {
                id: column

                x: 6
                y: 8
                width: parent.width - 12
                spacing: 2

                Label {
                    visible: scope.files.length > 0
                    leftPadding: 10
                    topPadding: 4
                    bottomPadding: 4
                    text: "Recent"
                    font.weight: Font.DemiBold
                    color: Theme.c.onSurfaceVariant
                }

                Repeater {
                    model: scope.files

                    Entry {
                        required property string modelData

                        width: parent.width
                        implicitHeight: 36
                        icon: "description"
                        title: modelData.split("/").pop()
                        onClicked: scope.launch(modelData)
                    }
                }

                Label {
                    visible: scope.tasks.length > 0
                    leftPadding: 10
                    topPadding: 4
                    bottomPadding: 4
                    text: "Tasks"
                    font.weight: Font.DemiBold
                    color: Theme.c.onSurfaceVariant
                }

                Repeater {
                    model: scope.tasks

                    Entry {
                        required property var modelData

                        width: parent.width
                        implicitHeight: 36
                        icon: "arrow_forward"
                        title: modelData.name
                        onClicked: {
                            Panels.close();
                            modelData.execute();
                        }
                    }
                }

                Rectangle {
                    visible: scope.files.length > 0 || scope.tasks.length > 0
                    x: 6
                    width: parent.width - 12
                    height: 1
                    color: Theme.stroke
                }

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

                Repeater {
                    model: scope.list.length === 1 ? ["Minimize", "Resize", "Maximize"] : []

                    Entry {
                        required property string modelData
                        width: parent.width
                        implicitHeight: 36
                        icon: modelData === "Resize" ? "open_in_full" : modelData === "Maximize" ? "crop_square" : "remove"
                        readonly property var target: scope.list.length ? Windows.list.find(w => w.id === Windows.find(scope.list[0])) : null
                        title: modelData === "Minimize" && target?.minimized ? "Restore" : modelData === "Maximize" && target?.maximized ? "Restore size" : modelData
                        onClicked: {
                            const id = target?.id;
                            if (id !== undefined)
                                Windows.control(title === "Restore" ? "restore" : modelData.toLowerCase(), id);
                            Panels.close();
                        }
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
