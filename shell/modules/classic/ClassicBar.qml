import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs.components
import qs.services
import qs.theme

PanelWindow {
    id: bar
    required property ShellScreen modelData
    required property var controller
    readonly property var tasks: Windows.list.slice().sort((a, b) => a.id - b.id)

    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: Theme.size.bar
    exclusiveZone: implicitHeight
    color: "#d4d0c8"
    WlrLayershell.namespace: "igris-classic-bar"

    function menu(x, items) {
        controller.context(x, screen.height - height, items);
    }

    Rectangle {
        y: 1
        width: parent.width
        height: 1
        color: "white"
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: mouse => bar.menu(mouse.x, [
            {name: "Show Desktop", run: () => Quickshell.execDetached(["igris", "desktop", "show"])},
            {name: "Restore All Windows", run: () => Quickshell.execDetached(["igris", "desktop", "restore"])},
            {name: "Task Manager...", divider: true, run: () => Panels.open = "taskmgr"},
            {name: "Properties", run: () => Panels.open = "classicOptions"}
        ])
    }

    ClassicButton {
        id: start
        x: 2
        y: 4
        width: 56
        height: 22
        text: "Start"
        icon: "flag"
        chosen: Panels.open === "launcher"
        onClicked: Panels.toggle("launcher")
    }

    Row {
        id: quick
        x: 63
        y: 4
        spacing: 3
        visible: Settings.classicQuick && bar.width > 440
        Bevel { width: 3; height: 22; thin: true }

        Repeater {
            model: [
                {icon: "desktop", run: () => Quickshell.execDetached(["igris", "desktop", "show"])},
                {icon: "folder", run: () => Places.open("explorer")},
                {icon: "terminal", run: () => Quickshell.execDetached(["foot"])}
            ]
            Item {
                required property var modelData
                width: 22
                height: 22
                Bevel {
                    anchors.fill: parent
                    visible: hit.containsMouse
                    sunken: hit.pressed
                    thin: true
                }
                ClassicIcon {
                    anchors.centerIn: parent
                    icon: parent.modelData.icon
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        Panels.close();
                        parent.modelData.run();
                    }
                }
            }
        }
        Bevel { width: 3; height: 22; thin: true }
    }

    ListView {
        id: buttons
        x: quick.visible ? quick.x + quick.width + 5 : 63
        y: 4
        width: Math.max(0, tray.x - x - 4)
        height: 22
        orientation: ListView.Horizontal
        spacing: 3
        model: bar.tasks
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: Bevel {
            id: task
            required property var modelData
            readonly property int windowId: modelData.id
            readonly property var app: Windows.entry(modelData)
            width: Math.max(55, Math.min(158, Math.floor((buttons.width + 3) / Math.max(1, buttons.count)) - 3))
            height: 22
            sunken: modelData.focused
            face: sunken ? "#eae8e4" : Windows.urgent.includes(modelData.app) ? "#f4ac58" : "#d4d0c8"

            ClassicIcon {
                x: 4
                y: 3
                icon: task.modelData.app === "foot" ? "terminal" : "programs"
                app: task.modelData.app === "foot" ? "" : task.app?.icon ?? ""
            }
            ClassicText {
                x: 24
                height: parent.height
                width: parent.width - x - 5
                text: task.modelData.title || task.app?.name || task.modelData.app
                font.bold: task.sunken
                elide: Text.ElideRight
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: mouse => {
                    if (mouse.button !== Qt.RightButton)
                        Panels.close();
                    const id = task.windowId;
                    const minimize = () => Windows.minimize(id);
                    if (mouse.button === Qt.RightButton) {
                        const items = [{name: task.modelData.minimized ? "Restore" : "Switch To", run: () => Windows.focus(id)}];
                        if (!task.modelData.minimized)
                            items.push({name: "Minimize", run: minimize},
                                {name: "Resize", run: () => Windows.control("resize", id)},
                                {name: "Full Screen", run: () => I3.dispatch("[con_id=" + id + "] fullscreen toggle")},
                                {name: task.modelData.floating ? "Tile" : "Float", run: () => I3.dispatch("[con_id=" + id + "] floating toggle")});
                        const app = task.app;
                        if (app)
                            items.push({name: "New Window", run: () => Search.launch(app)});
                        items.push({name: "Close", divider: true, run: () => Windows.close(id)});
                        bar.menu(mapToItem(bar.contentItem, mouse.x, 0).x, items);
                    } else if (mouse.button === Qt.MiddleButton) {
                        if (task.app)
                            Search.launch(task.app);
                    } else if (task.sunken)
                        minimize();
                    else
                        Windows.focus(id);
                }
            }
        }
    }

    Bevel {
        id: tray
        anchors.right: parent.right
        anchors.rightMargin: 2
        y: 4
        height: 22
        width: Math.min(bar.width * 0.5, area.width + 8)
        sunken: true
        thin: true
        clip: true

        Row {
            id: area
            anchors.right: parent.right
            anchors.rightMargin: 4
            y: 2
            spacing: 2

            Repeater {
                model: SystemTray.items
                TrayTile { host: bar; width: 18; height: 18 }
            }
            ClassicIcon {
                icon: "network"
                opacity: Net.online ? 1 : 0.6
                y: 1
                MouseArea {
                    anchors.fill: parent
                    onClicked: Panels.settings("network")
                }
            }
            ClassicIcon {
                icon: "sound"
                y: 1
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => mouse.button === Qt.RightButton ? Panels.open = "audio" : Panels.toggle("classicVolume")
                    onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
                }
            }
            ClassicText {
                visible: Settings.classicClock
                height: 18
                width: Math.max(47, implicitWidth + 8)
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatTime(bar.controller.clock, Settings.clock24 ? "HH:mm" : "h:mm AP")
                MouseArea { anchors.fill: parent; onClicked: Panels.toggle("classicDate") }
            }
        }
    }
}
