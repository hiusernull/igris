import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var running: ToplevelManager.toplevels.values
    readonly property var items: {
        const apps = DesktopEntries.applications.values;
        const list = Settings.pinned.map(id => apps.find(a => a.id === id)).filter(e => e).map(entry => ({
                    entry,
                    pinned: true
                }));
        for (const t of running) {
            const entry = DesktopEntries.heuristicLookup(t.appId);
            if (!list.some(i => i.entry && entry && i.entry.id === entry.id) && !list.some(i => i.appId === t.appId))
                list.push({
                    entry,
                    appId: t.appId,
                    pinned: false
                });
        }
        return list;
    }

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

    screen: modelData
    anchors.bottom: true
    implicitWidth: dock.width + 40
    implicitHeight: 76
    exclusiveZone: 70
    color: "transparent"
    WlrLayershell.namespace: "igris-dock"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        id: dock

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        width: row.width + 20
        height: 58
        radius: 18
        color: Theme.alpha(Theme.c.surfaceContainer, 0.9)
        border.width: 1
        border.color: Theme.alpha(Theme.c.outlineVariant, 0.6)

        Row {
            id: row

            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: root.items

                Item {
                    id: app

                    required property var modelData
                    readonly property int count: root.windows(modelData).length
                    readonly property bool focused: root.windows(modelData).some(t => t.activated)

                    width: 46
                    height: 50

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 1
                        width: 44
                        height: 44
                        radius: 12
                        color: area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"
                        scale: area.pressed ? 0.9 : area.containsMouse ? 1.18 : 1
                        transformOrigin: Item.Bottom

                        Behavior on scale {
                            NumberAnimation {
                                duration: 220
                                easing.type: Easing.OutBack
                            }
                        }

                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 34
                            asynchronous: true
                            source: Quickshell.iconPath(app.modelData.entry?.icon ?? app.modelData.appId, "application-x-executable")
                        }
                    }

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        visible: app.count > 0
                        width: app.focused ? 14 : 5
                        height: 4
                        radius: 2
                        color: app.focused ? Theme.c.primary : Theme.c.onSurfaceVariant

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.anim.fast
                            }
                        }
                    }

                    MouseArea {
                        id: area

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.MiddleButton)
                                root.windows(app.modelData).forEach(t => t.close());
                            else if (app.modelData.entry || app.count > 0)
                                root.open(app.modelData);
                        }
                    }
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 34
                color: Theme.alpha(Theme.c.outlineVariant, 0.8)
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 44
                height: 44
                radius: 12
                color: Panels.open === "launcher" ? Theme.c.primary : gridArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                Icon {
                    anchors.centerIn: parent
                    text: "apps"
                    size: 28
                    color: Panels.open === "launcher" ? Theme.c.onPrimary : Theme.c.onSurface
                }

                MouseArea {
                    id: gridArea

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Panels.toggle("launcher")
                }
            }
        }
    }
}
