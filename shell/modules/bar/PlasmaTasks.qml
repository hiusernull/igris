import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Widgets
import qs.theme
import qs.services

Item {
    id: tasks
    required property var bar
    readonly property int count: bar.groups.length
    readonly property int unit: Math.max(34, Math.min(bar.compact ? 42 : 47, Math.floor(width / Math.max(1, count))))
    readonly property bool overflow: unit * count > width

    function launch(group) {
        if (group.entry)
            Search.launch(group.entry);
    }

    function activate(group, button) {
        if (group.windows.length > 1) {
            bar.menu("group", button, group.key);
            return;
        }
        Panels.close();
        const window = group.windows[0];
        if (!window)
            launch(group);
        else if (window.focused)
            I3.dispatch("[con_id=" + window.id + "] move scratchpad");
        else
            Windows.focus(window.id);
    }

    function page(direction) {
        const step = Math.max(1, Math.floor(list.width / unit));
        list.contentX = Math.min(Math.max(0, list.contentWidth - list.width), Math.max(0, list.contentX + direction * step * unit));
    }

    ListView {
        id: list
        width: Math.max(0, Math.min(tasks.width - (tasks.overflow ? more.width + 1 : 0), tasks.count * tasks.unit))
        height: tasks.height
        model: tasks.bar.groups
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        clip: true

        delegate: Item {
            id: cell
            required property var modelData
            readonly property bool current: modelData.windows.some(w => w.focused)
            readonly property bool urgent: modelData.windows.some(w => Windows.urgent.includes(w.app))
            width: tasks.unit
            height: list.height

            PlasmaButton {
                id: task
                bar: tasks.bar
                width: cell.width - 2
                title: cell.modelData.name + (cell.modelData.windows.length > 1 ? " (" + cell.modelData.windows.length + ")" : "")
                selected: cell.current || (bar.menuActive && bar.menuKey === cell.modelData.key)
                onActivated: tasks.activate(cell.modelData, task)
                alternate: () => bar.menu("group", task, cell.modelData.key)
                middle: () => tasks.launch(cell.modelData)
                wheelAction: direction => {
                    const windows = cell.modelData.windows;
                    if (windows.length > 1) {
                        const index = windows.findIndex(w => w.focused);
                        Panels.close();
                        Windows.focus(windows[index < 0 ? 0 : (index - direction + windows.length) % windows.length].id);
                    } else if (tasks.overflow)
                        tasks.page(-direction);
                }

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: tasks.unit < 40 ? 24 : 30
                    asynchronous: true
                    source: Quickshell.iconPath(cell.modelData.entry?.icon || cell.modelData.key, "application-x-executable")
                    scale: task.down ? 0.89 : 1
                    Behavior on scale {
                        NumberAnimation { duration: Theme.anim.fast }
                    }
                }
                Rectangle {
                    visible: cell.modelData.windows.length > 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: Theme.bottom ? 0 : parent.height - height
                    width: parent.width - 5
                    height: 3
                    radius: 1
                    color: cell.urgent ? Theme.c.error : cell.current ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.38)
                }
                Rectangle {
                    visible: cell.modelData.windows.length > 1
                    anchors.right: parent.right
                    y: Theme.bottom ? parent.height - height : 0
                    width: Math.max(14, number.implicitWidth + 6)
                    height: 15
                    radius: 4
                    color: Theme.c.primary
                    border.color: Theme.c.surface
                    Text {
                        id: number
                        anchors.centerIn: parent
                        text: cell.modelData.windows.length
                        color: Theme.c.onPrimary
                        font.family: Theme.font.sans
                        font.pixelSize: 10
                        font.bold: true
                    }
                }
            }
        }
    }

    PlasmaButton {
        id: more
        bar: tasks.bar
        visible: tasks.overflow
        anchors.right: parent.right
        width: 22
        title: "More Applications"
        glyph: "more_horiz"
        onActivated: bar.menu("applications", more)
        wheelAction: direction => tasks.page(-direction)
    }
}
