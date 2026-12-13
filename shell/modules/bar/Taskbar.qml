import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Row {
    id: root

    required property var window
    readonly property var running: ToplevelManager.toplevels.values
    readonly property var items: {
        const apps = DesktopEntries.applications.values;
        const list = Settings.taskbar.map(id => apps.find(a => a.id === id)).filter(e => e).map(entry => ({
                    entry,
                    appId: "",
                    pinned: true
                }));
        for (const t of running) {
            const entry = DesktopEntries.heuristicLookup(t.appId);
            if (!list.some(i => (i.entry && entry && i.entry.id === entry.id) || (!i.entry && i.appId === t.appId)))
                list.push({
                    entry,
                    appId: t.appId,
                    pinned: false
                });
        }
        return list;
    }
    property var peek: null
    property real peekAt: 0

    function windows(item) {
        return running.filter(t => {
            const entry = DesktopEntries.heuristicLookup(t.appId);
            return item.entry && entry ? entry.id === item.entry.id : t.appId === item.appId;
        });
    }

    function open(item) {
        const list = windows(item);
        if (list.length === 0) {
            Launches.record(item.entry.id);
            item.entry.execute();
            return;
        }
        const active = list.findIndex(t => t.activated);
        list[(active + 1) % list.length].activate();
    }

    spacing: 2

    Timer {
        id: show

        interval: 450
        property var item: null
        property real at: 0
        onTriggered: {
            root.peek = item;
            root.peekAt = at;
        }
    }

    Timer {
        id: hide

        interval: 300
        onTriggered: root.peek = null
    }

    Repeater {
        model: root.items

        Rectangle {
            id: task

            required property var modelData
            readonly property var list: root.windows(modelData)
            readonly property bool active: list.some(t => t.activated)

            anchors.verticalCenter: parent.verticalCenter
            width: 44
            height: 40
            radius: Theme.size.control
            color: area.pressed ? Theme.alpha(Theme.c.onSurface, 0.05) : active || area.containsMouse ? Theme.alpha(Theme.c.onSurface, active && area.containsMouse ? 0.12 : 0.08) : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: Theme.anim.fast
                }
            }

            IconImage {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -1
                implicitSize: 24
                asynchronous: true
                scale: area.pressed ? 0.86 : 1
                source: Quickshell.iconPath(task.modelData.entry?.icon ?? task.modelData.appId, "application-x-executable")

                Behavior on scale {
                    NumberAnimation {
                        duration: 120
                    }
                }
            }

            Rectangle {
                visible: task.list.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                width: task.active ? 16 : 6
                height: 3
                radius: 2
                color: task.active ? Theme.c.primary : Theme.c.onSurfaceVariant

                Behavior on width {
                    NumberAnimation {
                        duration: Theme.anim.normal
                        easing.type: Easing.OutCubic
                    }
                }
            }

            MouseArea {
                id: area

                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onEntered: {
                    hide.stop();
                    if (task.list.length === 0)
                        return;
                    show.item = task.modelData;
                    show.at = task.mapToItem(null, task.width / 2, 0).x;
                    if (root.peek)
                        show.triggered();
                    else
                        show.restart();
                }
                onExited: {
                    show.stop();
                    hide.restart();
                }
                onClicked: mouse => {
                    root.peek = null;
                    show.stop();
                    if (mouse.button === Qt.RightButton) {
                        Panels.target = task.modelData;
                        Panels.at = task.mapToItem(null, task.width / 2, 0).x;
                        Panels.toggle("jump");
                    } else if (mouse.button === Qt.MiddleButton || task.list.length === 0) {
                        if (task.modelData.entry) {
                            Launches.record(task.modelData.entry.id);
                            task.modelData.entry.execute();
                        }
                    } else {
                        root.open(task.modelData);
                    }
                }
            }
        }
    }

    PanelWindow {
        id: peekWindow

        screen: root.window.screen
        visible: root.peek !== null && Panels.open === ""
        anchors.left: true
        anchors.bottom: Theme.bottom
        anchors.top: !Theme.bottom
        margins.left: Math.max(8, root.peekAt - implicitWidth / 2)
        margins.bottom: Theme.bottom ? 6 : 0
        margins.top: Theme.bottom ? 0 : 6
        implicitWidth: Math.max(180, peekRow.implicitWidth + 16)
        implicitHeight: 148
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "igris-peek"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            radius: Theme.size.overlay
            color: Theme.acrylic
            border.width: 1
            border.color: Theme.stroke

            HoverHandler {
                onHoveredChanged: hovered ? hide.stop() : hide.restart()
            }

            Row {
                id: peekRow

                x: 8
                y: 8
                spacing: 6

                Repeater {
                    model: root.peek ? root.windows(root.peek) : []

                    Rectangle {
                        id: thumb

                        required property Toplevel modelData

                        width: 200
                        height: 132
                        radius: Theme.size.control
                        color: hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                        Row {
                            x: 8
                            y: 8
                            width: parent.width - 44
                            spacing: 6

                            IconImage {
                                implicitSize: 16
                                asynchronous: true
                                source: Quickshell.iconPath(DesktopEntries.heuristicLookup(thumb.modelData.appId)?.icon ?? thumb.modelData.appId, "application-x-executable")
                            }

                            Label {
                                width: parent.width - 22
                                text: thumb.modelData.title
                                elide: Text.ElideRight
                                font.pixelSize: Theme.font.small
                            }
                        }

                        Rectangle {
                            x: 8
                            y: 32
                            width: parent.width - 16
                            height: parent.height - 40
                            radius: Theme.size.control
                            color: Theme.alpha(Theme.c.onSurface, 0.05)
                            border.width: thumb.modelData.activated ? 1 : 0
                            border.color: Theme.c.primary

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: 44
                                asynchronous: true
                                source: Quickshell.iconPath(DesktopEntries.heuristicLookup(thumb.modelData.appId)?.icon ?? thumb.modelData.appId, "application-x-executable")
                            }
                        }

                        MouseArea {
                            id: hit

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) {
                                    thumb.modelData.close();
                                    return;
                                }
                                root.peek = null;
                                thumb.modelData.activate();
                            }
                        }

                        Rectangle {
                            visible: hit.containsMouse || closeHit.containsMouse
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 4
                            width: 26
                            height: 24
                            radius: Theme.size.control
                            color: closeHit.containsMouse ? "#c42b1c" : "transparent"

                            Icon {
                                anchors.centerIn: parent
                                text: "close"
                                size: 14
                                color: closeHit.containsMouse ? "#ffffff" : Theme.c.onSurface
                            }

                            MouseArea {
                                id: closeHit

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: thumb.modelData.close()
                            }
                        }
                    }
                }
            }
        }
    }
}
