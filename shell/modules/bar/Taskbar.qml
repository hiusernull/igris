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
    readonly property bool main: window.screen === Quickshell.screens[0]
    readonly property var items: Settings.taskbarWhere === 0 || (Settings.taskbarWhere === 1 && main) ? Windows.items : Windows.items.filter(i => i.pinned || Windows.group(i).some(t => t.screens.some(s => s.name === window.screen?.name)))
    property var peek: null
    property real peekAt: 0
    property int dragged: -1
    property int over: -1

    function move(item, to) {
        if (!item.entry)
            return;
        const list = Array.from(Settings.taskbar).filter(id => id !== item.entry.id);
        list.splice(Math.max(0, Math.min(list.length, to)), 0, item.entry.id);
        Settings.taskbar = list;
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
        onTriggered: if (!peekList.activeFocus)
            root.peek = null
    }

    Repeater {
        model: root.items

        Rectangle {
            id: task

            required property var modelData
            required property int index
            readonly property var list: Windows.group(modelData)
            readonly property bool active: list.some(t => t.activated)
            readonly property bool calling: Windows.calling(modelData)
            property bool blink: false

            anchors.verticalCenter: parent.verticalCenter
            width: 44
            height: Theme.size.bar - 8
            radius: Theme.size.control
            opacity: root.dragged === index ? 0.4 : 1
            border.width: root.dragged >= 0 && root.over === index && root.dragged !== index ? 2 : 0
            border.color: Theme.c.primary
            color: calling ? Theme.alpha("#f7630c", blink ? 0.45 : 0.25) : area.pressed ? Theme.alpha(Theme.c.onSurface, 0.05) : active || area.containsMouse ? Theme.alpha(Theme.c.onSurface, active && area.containsMouse ? 0.12 : 0.08) : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: Theme.anim.fast
                }
            }

            Timer {
                id: flash

                property int count: 0

                running: task.calling && count < 14
                repeat: true
                interval: 500
                onTriggered: {
                    count++;
                    task.blink = !task.blink;
                }
            }

            onCallingChanged: {
                flash.count = 0;
                blink = false;
            }

            IconImage {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -1
                implicitSize: Settings.taskbarSmall ? 20 : 24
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
                readonly property var unity: task.modelData.entry ? Windows.launcher[task.modelData.entry.id] ?? null : null
                readonly property int count: Settings.taskbarBadges && task.modelData.entry ? (unity?.countVisible ? unity.count : Notifs.badges[task.modelData.entry.id] ?? 0) : 0

                visible: count > 0
                x: parent.width / 2 + 3
                y: 4
                width: Math.max(16, badge.implicitWidth + 8)
                height: 16
                radius: 8
                color: Theme.c.primary
                border.width: 1
                border.color: Theme.c.surfaceContainer

                Text {
                    id: badge

                    anchors.centerIn: parent
                    text: parent.count > 99 ? "99+" : parent.count
                    color: Theme.c.onPrimary
                    font.family: Theme.font.sans
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Rectangle {
                readonly property var unity: task.modelData.entry ? Windows.launcher[task.modelData.entry.id] ?? null : null

                visible: (unity?.progressVisible ?? false) && task.list.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                width: 28
                height: 3
                radius: 2
                color: Theme.alpha(Theme.c.onSurface, 0.2)
                z: 1

                Rectangle {
                    width: parent.width * Math.max(0, Math.min(1, parent.unity?.progress ?? 0))
                    height: parent.height
                    radius: 2
                    color: "#16c60c"
                }
            }

            Rectangle {
                visible: task.list.length > 0
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                width: task.active || task.calling ? 16 : 6
                height: 3
                radius: 2
                color: task.calling ? "#f7630c" : task.active ? Theme.c.primary : Theme.c.onSurfaceVariant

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
                preventStealing: root.dragged >= 0

                property real origin: 0

                onPressed: mouse => origin = mouse.x
                onPositionChanged: mouse => {
                    if (!pressed || !(mouse.buttons & Qt.LeftButton) || !task.modelData.pinned)
                        return;
                    if (root.dragged < 0 && Math.abs(mouse.x - origin) > 10) {
                        root.dragged = task.index;
                        root.peek = null;
                        show.stop();
                    }
                    if (root.dragged >= 0)
                        root.over = Math.max(0, Math.min(root.items.length - 1, Math.floor(mapToItem(root, mouse.x, 0).x / (task.width + root.spacing))));
                }
                onReleased: {
                    if (root.dragged >= 0 && root.over >= 0 && root.over !== root.dragged)
                        root.move(task.modelData, root.over);
                    root.over = -1;
                    Qt.callLater(() => root.dragged = -1);
                }
                onEntered: {
                    hide.stop();
                    if (task.list.length === 0) {
                        show.stop();
                        root.peek = null;
                        return;
                    }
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
                    if (root.dragged >= 0)
                        return;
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
                        Windows.open(task.modelData);
                    }
                }
            }
        }
    }

    onPeekChanged: peekWindow.select(-1)

    PanelWindow {
        id: peekWindow

        readonly property var shown: root.peek ? Windows.group(root.peek) : []
        readonly property real room: Math.max(196, (screen?.width ?? root.window.width) - 16)
        readonly property real cell: Math.max(132, Math.min(200, (room - 10) / Math.max(1, shown.length) - 6))
        property int pick: -1
        property var picked: null

        function select(at) {
            pick = at >= 0 && at < shown.length ? at : -1;
            picked = pick >= 0 ? shown[pick] : null;
        }

        function step(by) {
            const n = shown.length;
            if (n === 0)
                return;
            select(pick < 0 ? (by > 0 ? 0 : n - 1) : (pick + by + n) % n);
            peekList.positionViewAtIndex(pick, ListView.Contain);
        }

        function choose(toplevel) {
            if (!toplevel)
                return;
            show.stop();
            hide.stop();
            root.peek = null;
            Windows.raise(toplevel);
        }

        function shut(toplevel) {
            if (toplevel)
                toplevel.close();
        }

        onShownChanged: {
            if (root.peek && shown.length === 0) {
                root.peek = null;
                return;
            }
            const at = shown.indexOf(picked);
            select(pick < 0 ? -1 : at >= 0 ? at : Math.min(pick, shown.length - 1));
        }

        screen: root.window.screen
        visible: root.peek !== null && shown.length > 0 && Panels.open === ""
        anchors.left: true
        anchors.bottom: Theme.bottom
        anchors.top: !Theme.bottom
        margins.left: Math.max(8, Math.min(room + 8 - implicitWidth, root.peekAt - implicitWidth / 2))
        margins.bottom: Theme.bottom ? 6 : 0
        margins.top: Theme.bottom ? 0 : 6
        implicitWidth: Math.min(room, Math.max(180, shown.length * (cell + 6) + 10))
        implicitHeight: 148
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "igris-peek"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            anchors.fill: parent
            radius: Theme.size.overlay
            color: Theme.acrylic
            border.width: 1
            border.color: Theme.stroke

            HoverHandler {
                id: inside

                onHoveredChanged: hovered ? hide.stop() : peekList.activeFocus ? null : hide.restart()
            }

            ListView {
                id: peekList

                x: 8
                y: 8
                width: parent.width - 16
                height: 132
                orientation: ListView.Horizontal
                spacing: 6
                clip: true
                focus: true
                interactive: contentWidth > width
                boundsBehavior: Flickable.StopAtBounds
                model: peekWindow.shown
                Accessible.role: Accessible.List
                Accessible.name: root.peek?.entry?.name ?? "Open windows"

                onActiveFocusChanged: {
                    if (activeFocus) {
                        hide.stop();
                        if (peekWindow.pick < 0)
                            peekWindow.select(Math.max(0, peekWindow.shown.findIndex(t => t.activated)));
                        positionViewAtIndex(peekWindow.pick, ListView.Contain);
                    } else if (!inside.hovered) {
                        hide.restart();
                    }
                }

                Keys.onPressed: event => {
                    const ctrl = event.modifiers & Qt.ControlModifier;
                    const back = event.modifiers & Qt.ShiftModifier;
                    if (event.key === Qt.Key_Right || event.key === Qt.Key_Down || (event.key === Qt.Key_Tab && !back))
                        peekWindow.step(1);
                    else if (event.key === Qt.Key_Left || event.key === Qt.Key_Up || event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && back))
                        peekWindow.step(-1);
                    else if (event.key === Qt.Key_Home) {
                        peekWindow.select(0);
                        positionViewAtBeginning();
                    } else if (event.key === Qt.Key_End) {
                        peekWindow.select(peekWindow.shown.length - 1);
                        positionViewAtEnd();
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                        peekWindow.choose(peekWindow.picked);
                    else if (event.key === Qt.Key_Delete || (ctrl && event.key === Qt.Key_W))
                        peekWindow.shut(peekWindow.picked);
                    else if (event.key === Qt.Key_Escape) {
                        show.stop();
                        hide.stop();
                        root.peek = null;
                    } else
                        return;
                    event.accepted = true;
                }

                delegate: Rectangle {
                    id: thumb

                    required property Toplevel modelData
                    required property int index
                    readonly property bool chosen: peekWindow.pick === index
                    readonly property string icon: Quickshell.iconPath(DesktopEntries.heuristicLookup(modelData.appId)?.icon ?? modelData.appId, "application-x-executable")

                    width: peekWindow.cell
                    height: 132
                    radius: Theme.size.control
                    color: chosen ? Theme.alpha(Theme.c.onSurface, hit.pressed ? 0.05 : 0.08) : "transparent"
                    border.width: chosen && peekList.activeFocus ? 2 : 0
                    border.color: Theme.c.onSurface
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.title
                    Accessible.focused: chosen && peekList.activeFocus
                    Accessible.onPressAction: peekWindow.choose(modelData)

                    HoverHandler {
                        onHoveredChanged: {
                            if (hovered)
                                peekWindow.select(thumb.index);
                            else if (thumb.chosen && !peekList.activeFocus)
                                peekWindow.select(-1);
                        }
                    }

                    Row {
                        x: 8
                        y: 8
                        width: parent.width - 44
                        spacing: 6

                        IconImage {
                            implicitSize: 16
                            asynchronous: true
                            source: thumb.icon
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
                            source: thumb.icon
                        }
                    }

                    MouseArea {
                        id: hit

                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        onClicked: mouse => mouse.button === Qt.MiddleButton ? peekWindow.shut(thumb.modelData) : peekWindow.choose(thumb.modelData)
                    }

                    Rectangle {
                        visible: thumb.chosen || closeHit.containsMouse
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 4
                        width: 26
                        height: 24
                        radius: Theme.size.control
                        color: closeHit.containsMouse ? (closeHit.pressed ? "#a52618" : "#c42b1c") : "transparent"
                        Accessible.role: Accessible.Button
                        Accessible.name: "Close " + thumb.modelData.title
                        Accessible.onPressAction: peekWindow.shut(thumb.modelData)

                        Icon {
                            anchors.centerIn: parent
                            name: "close"
                            size: 14
                            color: closeHit.containsMouse ? "#ffffff" : Theme.c.onSurface
                        }

                        MouseArea {
                            id: closeHit

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onClicked: peekWindow.shut(thumb.modelData)
                        }
                    }
                }
            }
        }
    }
}
