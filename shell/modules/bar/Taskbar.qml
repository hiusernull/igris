import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import "../../lib/winlayout.js" as Layout

Row {
    id: root

    required property var window
    readonly property bool main: window.screen === Quickshell.screens[0]
    readonly property var items: Settings.taskbarWhere === 0 || (Settings.taskbarWhere === 1 && main) ? Windows.items : Windows.items.filter(i => i.pinned || Windows.group(i).some(t => t.screens.some(s => s.name === window.screen?.name)))
    property var peek: null

    onPeekChanged: if (peek) {
        peekWindow.index = -1;
        Windows.refresh();
        Thumbs.refresh();
    }
    Connections {
        target: Panels

        function onOpenChanged() {
            if (Panels.open !== "") {
                show.stop();
                hide.stop();
                root.peek = null;
            }
        }
    }

    property real peekAt: 0
    property int dragged: -1
    property int over: -1

    function move(item, to) {
        if (!item.entry)
            return;
        const pinned = items.filter(i => i.pinned).map(i => i.entry.id);
        Settings.taskbar = Layout.movePin(Settings.taskbar, pinned, item.entry.id, to);
    }

    spacing: Theme.fluent ? 4 : 2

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

        interval: peekWindow.index < 0 ? 300 : 4500
        onTriggered: root.peek = null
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
            width: Theme.fluent ? 40 : 44
            height: Theme.size.bar - 8
            radius: Theme.size.control
            opacity: root.dragged === index ? 0.4 : 1
            border.width: root.dragged >= 0 && root.over === index && root.dragged !== index ? 2 : active && Theme.fluent ? 1 : 0
            border.color: border.width === 2 ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.07)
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
                source: Theme.fluent && task.modelData.entry?.id === "pcmanfm-qt" ? Qt.resolvedUrl("../../assets/windows/folder.svg") : Quickshell.iconPath(task.modelData.entry?.icon ?? task.modelData.appId, "application-x-executable")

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
                anchors.bottomMargin: 1
                width: task.active || task.calling ? 16 : 6
                height: 3
                radius: 1.5
                color: task.calling ? "#f7630c" : task.active ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.55)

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
                    const previous = peekWindow.index >= 0 ? root.peek : null;
                    root.peek = null;
                    show.stop();
                    if (mouse.button !== Qt.RightButton)
                        Panels.close();
                    if (mouse.button === Qt.RightButton) {
                        Panels.target = task.modelData;
                        Panels.at = task.mapToItem(null, task.width / 2, 0).x;
                        Panels.toggle("jump");
                    } else if (mouse.button === Qt.MiddleButton || (mouse.modifiers & Qt.ShiftModifier) || task.list.length === 0) {
                        if (task.modelData.entry) {
                            Launches.record(task.modelData.entry.id);
                            task.modelData.entry.execute();
                        }
                    } else if (task.list.length > 1 && Theme.fluent) {
                        if (previous !== task.modelData) {
                            root.peekAt = task.mapToItem(null, task.width / 2, 0).x;
                            root.peek = task.modelData;
                            peekWindow.index = 0;
                            hide.restart();
                        }
                    } else {
                        Windows.open(task.modelData);
                    }
                }
            }
        }
    }

    PanelWindow {
        id: peekWindow

        readonly property var group: root.peek ? Windows.group(root.peek) : []
        property int index: -1

        onGroupChanged: {
            if (!group.length)
                root.peek = null;
            index = Math.min(index, group.length - 1);
        }

        function step(by) {
            if (!group.length)
                return;
            hide.restart();
            index = (index + by + group.length) % group.length;
            const left = (snapGroup.visible ? 206 : 0) + index * 206;
            viewport.contentX = Math.max(0, Math.min(left, Math.max(viewport.contentX, left + 200 - viewport.width)));
        }

        screen: root.window.screen
        visible: group.length > 0 && Panels.open === ""
        onVisibleChanged: if (!visible) {
            index = -1;
            viewport.contentX = 0;
        }
        anchors.left: true
        anchors.bottom: Theme.bottom
        anchors.top: !Theme.bottom
        margins.left: Layout.previewLeft(root.peekAt, implicitWidth, root.window.width)
        margins.bottom: Theme.bottom ? 6 : 0
        margins.top: Theme.bottom ? 0 : 6
        implicitWidth: Math.min(root.window.width - 16, Math.max(180, peekRow.implicitWidth + 16))
        implicitHeight: 148
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "igris-peek"
        WlrLayershell.keyboardFocus: index >= 0 ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            radius: Theme.size.overlay
            color: Theme.acrylic
            border.width: 1
            border.color: Theme.stroke

            HoverHandler {
                onHoveredChanged: hovered ? hide.stop() : hide.restart()
            }

            Flickable {
                id: viewport

                anchors.fill: parent
                anchors.margins: 8
                clip: true
                focus: true
                contentWidth: peekRow.implicitWidth
                contentHeight: height
                flickableDirection: Flickable.HorizontalFlick
                boundsBehavior: Flickable.StopAtBounds
                Keys.onLeftPressed: peekWindow.step(-1)
                Keys.onRightPressed: peekWindow.step(1)
                Keys.onEscapePressed: root.peek = null
                Keys.onReturnPressed: {
                    const selected = peekWindow.group[peekWindow.index];
                    root.peek = null;
                    if (selected)
                        Windows.raise(selected);
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => viewport.contentX = Math.max(0, Math.min(viewport.contentWidth - viewport.width, viewport.contentX - Math.sign(event.angleDelta.y) * 206))
                }

                Row {
                    id: peekRow

                    spacing: 6

                    Rectangle {
                        id: snapGroup

                        readonly property var first: root.peek ? Windows.group(root.peek)[0] ?? null : null
                        readonly property var members: first ? Windows.snapped(first) : []
                        readonly property real originX: Math.min(...members.map(w => w.x))
                        readonly property real originY: Math.min(...members.map(w => w.y))
                        readonly property real span: Math.max(1, ...members.map(w => w.x + w.width)) - originX
                        readonly property real drop: Math.max(1, ...members.map(w => w.y + w.height)) - originY
                        readonly property real ratio: Math.min(stage.width / span, stage.height / drop)

                        visible: members.length > 1
                        width: 200
                        height: 132
                        radius: Theme.size.control
                        color: groupHit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                        Row {
                            x: 8
                            y: 8
                            spacing: 6

                            Icon {
                                name: "grid_view"
                                size: 16
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Label {
                                text: "Group"
                                font.pixelSize: Theme.font.small
                            }
                        }

                        Item {
                            id: stage

                            x: 8
                            y: 32
                            width: parent.width - 16
                            height: parent.height - 40

                            Repeater {
                                model: snapGroup.members

                                Rectangle {
                                    required property var modelData

                                    x: (stage.width - snapGroup.span * snapGroup.ratio) / 2 + (modelData.x - snapGroup.originX) * snapGroup.ratio
                                    y: (stage.height - snapGroup.drop * snapGroup.ratio) / 2 + (modelData.y - snapGroup.originY) * snapGroup.ratio
                                    width: modelData.width * snapGroup.ratio - 2
                                    height: modelData.height * snapGroup.ratio - 2
                                    radius: 3
                                    color: Theme.alpha(Theme.c.onSurface, 0.08)
                                    border.width: 1
                                    border.color: Theme.stroke

                                    IconImage {
                                        anchors.centerIn: parent
                                        implicitSize: Math.min(24, parent.height - 6)
                                        visible: !piece.ready
                                        asynchronous: true
                                        source: Quickshell.iconPath(Windows.entry(parent.modelData)?.icon ?? parent.modelData.app, "application-x-executable")
                                    }

                                    Thumb {
                                        id: piece

                                        anchors.fill: parent
                                        anchors.margins: 1
                                        window: parent.modelData.id
                                    }
                                }
                            }
                        }

                        MouseArea {
                            id: groupHit

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                const name = snapGroup.members[0].workspace;
                                root.peek = null;
                                I3.dispatch(`workspace "${name.replace(/"/g, "")}"`);
                            }
                        }
                    }

                    Repeater {
                        model: peekWindow.group

                        Rectangle {
                            id: thumb

                            required property Toplevel modelData
                            required property int index

                            width: 200
                            height: 132
                            radius: Theme.size.control
                            color: hit.containsMouse || peekWindow.index === index ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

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
                                    visible: !shot.ready
                                    source: Quickshell.iconPath(DesktopEntries.heuristicLookup(thumb.modelData.appId)?.icon ?? thumb.modelData.appId, "application-x-executable")
                                }

                                Thumb {
                                    id: shot

                                    anchors.fill: parent
                                    anchors.margins: 1
                                    window: Windows.find(thumb.modelData)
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
                                    Windows.raise(thumb.modelData);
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
                                    name: "close"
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
}
