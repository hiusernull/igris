import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.services
import qs.theme

PanelWindow {
    id: panel

    required property ShellScreen modelData
    readonly property string outputName: modelData?.name ?? ""
    readonly property int controlHeight: frame.height - 6
    readonly property int inset: width < 620 ? 5 : 9
    readonly property bool compact: width < 760
    readonly property var workspaces: I3.workspaces.values.filter(w => w.monitor?.name === outputName).sort((a, b) => a.number - b.number)
    readonly property var current: workspaces.find(w => w.active || w.focused) ?? workspaces[0]
    readonly property var groups: {
        const apps = DesktopEntries.applications.values;
        const groups = [];
        for (const id of Settings.kdePins) {
            const entry = apps.find(app => app.id === id);
            if (entry && !groups.some(item => item.key === id))
                groups.push({key: id, name: entry.name, entry, pinned: true, windows: []});
        }
        for (const window of Windows.list.slice().sort((a, b) => a.id - b.id)) {
            if (!window.minimized && window.output !== outputName)
                continue;
            const entry = Windows.entry(window);
            const key = entry?.id || window.app || String(window.id);
            let group = groups.find(item => item.key === key);
            if (!group) {
                group = {key, name: entry?.name || window.app || window.title, entry, pinned: false, windows: []};
                groups.push(group);
            }
            group.windows.push(window);
        }
        return groups;
    }

    property var hintSource: null
    property bool showingHint: false
    property string menuType: "panel"
    property string menuKey: ""
    property real menuX: 0
    readonly property bool menuActive: Panels.open === "plasmaPanelMenu" && (Panels.target?.plasmaScreen ?? I3.focusedMonitor?.name ?? Quickshell.screens[0]?.name) === outputName

    screen: modelData
    anchors {
        top: !Theme.bottom
        bottom: Theme.bottom
        left: true
        right: true
    }
    implicitHeight: Theme.size.bar
    exclusiveZone: Theme.size.bar
    color: "transparent"
    mask: Region { item: frame }
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    function menu(kind, item, key = "") {
        const same = menuActive && kind === menuType && key === menuKey;
        Panels.close();
        if (same || Panels.locked)
            return;
        menuType = kind;
        menuKey = key;
        menuX = item.mapToItem(contentItem, item.width / 2, 0).x;
        Panels.target = {plasmaScreen: outputName};
        Panels.open = "plasmaPanelMenu";
    }

    function offerHint(source) {
        if (!Panels.open && source.title) {
            hintSource = source;
            hintDelay.restart();
        }
    }

    function clearHint(source) {
        if (!source || source === hintSource) {
            hintDelay.stop();
            showingHint = false;
            hintSource = null;
        }
    }

    function desktop(action) {
        Panels.close();
        Quickshell.execDetached(["igris", "desktop", action]);
    }

    function cycle(direction) {
        const index = workspaces.indexOf(current);
        if (index >= 0) {
            Panels.close();
            workspaces[(index - direction + workspaces.length) % workspaces.length].activate();
        }
    }

    Component.onCompleted: {
        ++Keyboard.users;
        ++Windows.users;
    }
    Component.onDestruction: {
        --Keyboard.users;
        --Windows.users;
        if (menuActive)
            Panels.close();
    }

    IdleInhibitor {
        window: panel
        enabled: Display.awake && panel.modelData === Quickshell.screens[0]
    }

    Connections {
        target: Panels
        function onOpenChanged() {
            panel.clearHint(null);
            if (Panels.open !== "plasmaPanelMenu") {
                if (Panels.target?.plasmaScreen)
                    Panels.target = null;
                panel.menuType = "panel";
                panel.menuKey = "";
            }
        }
    }

    Timer {
        id: hintDelay
        interval: 500
        onTriggered: panel.showingHint = !!panel.hintSource?.hovered
    }

    LazyLoader {
        active: panel.showingHint && !!panel.hintSource
        PanelWindow {
            screen: panel.modelData
            anchors { left: true; top: !Theme.bottom; bottom: Theme.bottom }
            margins {
                top: Theme.bottom ? 0 : Theme.size.bar + 4
                bottom: Theme.bottom ? Theme.size.bar + 4 : 0
                left: Math.max(5, Math.min(panel.width - implicitWidth - 5, (panel.hintSource?.mapToItem(panel.contentItem, panel.hintSource.width / 2, 0).x ?? 0) - implicitWidth / 2))
            }
            TextMetrics {
                id: hintMetrics
                text: panel.hintSource?.title ?? ""
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body
            }
            implicitWidth: Math.min(340, panel.width - 10, Math.ceil(hintMetrics.advanceWidth) + 24)
            implicitHeight: Theme.font.body + 20
            mask: Region {}
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-plasma-hint"
            color: "transparent"
            Rectangle {
                anchors.fill: parent
                radius: 5
                color: Theme.c.surfaceContainer
                border.color: Theme.c.outlineVariant
                Text {
                    anchors.centerIn: parent
                    width: parent.width - 20
                    text: hintMetrics.text
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.body
                    color: Theme.c.onSurface
                }
            }
        }
    }

    LazyLoader {
        active: panel.menuActive
        PlasmaMenu { bar: panel }
    }

    Rectangle {
        x: frame.x - 1
        y: frame.y - (Theme.bottom ? 1 : 0)
        width: frame.width + 2
        height: frame.height + 2
        radius: frame.radius + 1
        color: Theme.alpha("black", 0.13)
    }

    Rectangle {
        id: frame
        x: panel.inset
        y: Theme.bottom ? 2 : 7
        width: parent.width - x * 2
        height: parent.height - 9
        radius: 8
        color: Theme.alpha(Theme.c.surfaceContainer, Settings.transparency && !Settings.contrast ? Math.max(0.82, Settings.opacity / 100) : 1)
        border.color: Theme.alpha(Theme.c.onSurface, 0.16)

        MouseArea {
            id: background
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton) {
                    panel.menu("panel", background);
                    panel.menuX = mouse.x + frame.x;
                } else
                    Panels.close();
            }
            onWheel: wheel => panel.cycle(wheel.angleDelta.y > 0 ? 1 : -1)
        }

        PlasmaButton {
            id: kickoff
            bar: panel
            x: 4
            anchors.verticalCenter: parent.verticalCenter
            width: panel.compact ? 36 : 42
            title: "Application Launcher"
            popup: "launcher"
            middle: () => Panels.toggle("runner")

            Item {
                anchors.centerIn: parent
                width: 28
                height: 28
                Repeater {
                    model: [[1, 2, 6, "#1abc9c"], [5, 11, 6, "#3daee9"], [1, 20, 6, "#8c6bd7"]]
                    Rectangle {
                        required property var modelData
                        x: modelData[0]
                        y: modelData[1]
                        width: modelData[2]
                        height: width
                        radius: width / 2
                        color: Settings.contrast ? Theme.c.primary : modelData[3]
                    }
                }
                Rectangle {
                    x: 8
                    y: 5
                    width: 17
                    height: 17
                    color: "transparent"
                    rotation: 45
                    Rectangle { anchors.right: parent.right; width: 5; height: parent.height; color: Settings.contrast ? Theme.c.primary : "#3daee9" }
                    Rectangle { width: parent.width; height: 5; color: Settings.contrast ? Theme.c.primary : "#3daee9" }
                }
            }
        }

        PlasmaPager {
            id: pager
            bar: panel
            anchors.left: kickoff.right
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            visible: panel.width >= 470
        }

        PlasmaTasks {
            bar: panel
            anchors.left: pager.visible ? pager.right : kickoff.right
            anchors.leftMargin: 6
            anchors.right: tray.left
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            height: panel.controlHeight
        }

        PlasmaStatus {
            id: tray
            bar: panel
            anchors.right: parent.right
            anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}
