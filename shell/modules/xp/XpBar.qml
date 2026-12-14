import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.I3
import Quickshell.Services.SystemTray
import qs.theme
import qs.components
import qs.services
import "../../lib/xp.js" as Xp

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var pal: Xp.palette(Theme.mode, Settings.contrast, Theme.c)
    readonly property var groups: Xp.groupTasks(Windows.running, id => DesktopEntries.heuristicLookup(id))
    readonly property int barHeight: Math.round(32 * Math.max(1, Theme.font.zoom))
    property bool trayExpanded: true
    property var popupGroup: null
    property real popupX: 0
    property bool startMenuOpen: false
    property var taskMenuGroup: null
    property real taskMenuX: 0

    readonly property var quickApps: {
        const apps = DesktopEntries.applications.values;
        const picks = [];
        for (const id of Settings.taskbar) {
            const entry = apps.find(a => a.id === id);
            if (entry && picks.length < 3)
                picks.push(entry);
        }
        return picks;
    }

    function closeMenus() {
        popupGroup = null;
        startMenuOpen = false;
        taskMenuGroup = null;
    }

    screen: modelData
    anchors {
        top: !Theme.bottom
        bottom: Theme.bottom
        left: true
        right: true
    }
    implicitHeight: barHeight
    exclusiveZone: barHeight
    exclusionMode: ExclusionMode.Normal
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    Connections {
        target: Panels

        function onOpenChanged() {
            if (Panels.open !== "")
                root.closeMenus();
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Rectangle {
        id: bar

        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.pal.barEdge }
            GradientStop { position: 0.1; color: root.pal.barTop }
            GradientStop { position: 0.45; color: root.pal.barMid }
            GradientStop { position: 0.9; color: root.pal.barMid }
            GradientStop { position: 1.0; color: root.pal.barLow }
        }

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: Theme.bottom ? parent.top : undefined
            anchors.bottom: Theme.bottom ? undefined : parent.bottom
            height: 1
            color: root.pal.barEdge
        }

        Rectangle {
            id: startButton

            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: startRow.implicitWidth + 24
            topRightRadius: 12
            bottomRightRadius: 12
            border.width: 1
            border.color: "#1b591d"
            gradient: Gradient {
                GradientStop {
                    position: 0.0
                    color: Panels.open === "launcher" || startHit.pressed ? root.pal.startPressed : startHit.containsMouse ? root.pal.startHover : root.pal.startTop
                }
                GradientStop {
                    position: 0.45
                    color: Panels.open === "launcher" || startHit.pressed ? root.pal.startPressed : startHit.containsMouse ? root.pal.startHover : root.pal.startMid
                }
                GradientStop {
                    position: 1.0
                    color: root.pal.startLow
                }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.rightMargin: 6
                height: 2
                color: Qt.rgba(1, 1, 1, 0.35)
            }

            Row {
                id: startRow

                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -2
                spacing: 6

                Grid {
                    anchors.verticalCenter: parent.verticalCenter
                    columns: 2
                    spacing: 2

                    Rectangle { width: 6; height: 6; radius: 1; color: "#f35325" }
                    Rectangle { width: 6; height: 6; radius: 1; color: "#81bc06" }
                    Rectangle { width: 6; height: 6; radius: 1; color: "#05a6f0" }
                    Rectangle { width: 6; height: 6; radius: 1; color: "#ffba08" }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "start"
                    color: root.pal.startText
                    font.family: Theme.font.sans
                    font.pixelSize: Math.round(15 * Theme.font.zoom)
                    font.bold: true
                    font.italic: true
                    style: Text.Raised
                    styleColor: "#144715"
                }
            }

            MouseArea {
                id: startHit

                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        Panels.close();
                        root.popupGroup = null;
                        root.taskMenuGroup = null;
                        root.startMenuOpen = !root.startMenuOpen;
                    } else {
                        root.closeMenus();
                        Panels.toggle("launcher");
                    }
                }
            }
        }

        Row {
            id: quickLaunch

            anchors.left: startButton.right
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            visible: root.width >= 640

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: root.barHeight - 12
                color: Qt.rgba(0, 0, 0, 0.25)

                Rectangle {
                    x: 1
                    width: 1
                    height: parent.height
                    color: Qt.rgba(1, 1, 1, 0.22)
                }
            }

            Rectangle {
                width: 24
                height: root.barHeight - 8
                radius: 2
                color: deskHit.pressed ? Qt.rgba(0, 0, 0, 0.22) : deskHit.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : "transparent"
                border.width: deskHit.containsMouse ? 1 : 0
                border.color: Qt.rgba(1, 1, 1, 0.35)

                Icon {
                    anchors.centerIn: parent
                    name: "desktop_windows"
                    size: 16
                    color: "#ffffff"
                }

                MouseArea {
                    id: deskHit

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["igris", "desktop", "show"])
                }
            }

            Repeater {
                model: root.quickApps

                Rectangle {
                    id: qlItem

                    required property var modelData

                    width: 24
                    height: root.barHeight - 8
                    radius: 2
                    color: qlHit.pressed ? Qt.rgba(0, 0, 0, 0.22) : qlHit.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : "transparent"
                    border.width: qlHit.containsMouse ? 1 : 0
                    border.color: Qt.rgba(1, 1, 1, 0.35)

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 16
                        asynchronous: true
                        source: Quickshell.iconPath(qlItem.modelData.icon, "application-x-executable")
                    }

                    MouseArea {
                        id: qlHit

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Launches.record(qlItem.modelData.id);
                            qlItem.modelData.execute();
                        }
                    }
                }
            }

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 2
                height: root.barHeight - 12
                color: Qt.rgba(0, 0, 0, 0.25)

                Rectangle {
                    x: 1
                    width: 1
                    height: parent.height
                    color: Qt.rgba(1, 1, 1, 0.22)
                }
            }
        }

        Item {
            id: taskArea

            anchors.left: quickLaunch.visible ? quickLaunch.right : startButton.right
            anchors.leftMargin: 6
            anchors.right: trayArea.left
            anchors.rightMargin: 6
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            clip: true

            Row {
                id: taskRow

                readonly property int count: Math.max(1, root.groups.length)
                readonly property int buttonWidth: Math.max(72, Math.min(168, Math.floor((taskArea.width - (count - 1) * 3) / count)))

                anchors.verticalCenter: parent.verticalCenter
                spacing: 3

                Repeater {
                    model: root.groups

                    Rectangle {
                        id: taskButton

                        required property var modelData
                        readonly property bool grouped: modelData.count > 1
                        readonly property bool active: modelData.active || (root.popupGroup !== null && root.popupGroup.key === modelData.key)
                        readonly property bool calling: Windows.urgent.length > 0 && modelData.windows.some(w => Windows.urgent.includes(w.appId))
                        property bool blink: false

                        width: taskRow.buttonWidth
                        height: root.barHeight - 6
                        radius: 3
                        border.width: 1
                        border.color: active ? root.pal.taskActiveBorder : root.pal.taskBorder
                        gradient: Gradient {
                            GradientStop {
                                position: 0.0
                                color: taskButton.calling && taskButton.blink ? root.pal.taskUrgentTop : taskButton.active ? root.pal.taskActiveTop : taskHit.containsMouse ? root.pal.barEdge : root.pal.taskTop
                            }
                            GradientStop {
                                position: 1.0
                                color: taskButton.calling && taskButton.blink ? root.pal.taskUrgentLow : taskButton.active ? root.pal.taskActiveLow : root.pal.taskLow
                            }
                        }

                        Timer {
                            property int ticks: 0

                            running: taskButton.calling && ticks < 14
                            repeat: true
                            interval: 500
                            onTriggered: {
                                ticks++;
                                taskButton.blink = !taskButton.blink;
                            }
                        }

                        Rectangle {
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 1
                            height: 1
                            color: taskButton.active ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(1, 1, 1, 0.35)
                        }

                        Row {
                            anchors.fill: parent
                            anchors.leftMargin: 6
                            anchors.rightMargin: 6
                            spacing: 5

                            IconImage {
                                anchors.verticalCenter: parent.verticalCenter
                                implicitSize: 16
                                asynchronous: true
                                source: Quickshell.iconPath(taskButton.modelData.icon, "application-x-executable")
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 16 - 5 - (taskButton.grouped ? 16 : 0)
                                text: taskButton.grouped ? taskButton.modelData.count + " " + taskButton.modelData.label : taskButton.modelData.label
                                elide: Text.ElideRight
                                color: taskButton.active ? root.pal.taskActiveText : root.pal.taskText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                                font.bold: taskButton.active
                            }

                            Text {
                                visible: taskButton.grouped
                                anchors.verticalCenter: parent.verticalCenter
                                text: "▴"
                                color: taskButton.active ? root.pal.taskActiveText : root.pal.taskText
                                font.pixelSize: 10
                            }
                        }

                        MouseArea {
                            id: taskHit

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => {
                                if (mouse.button === Qt.RightButton) {
                                    Panels.close();
                                    root.popupGroup = null;
                                    root.startMenuOpen = false;
                                    root.taskMenuX = taskButton.mapToItem(null, 0, 0).x;
                                    root.taskMenuGroup = taskButton.modelData;
                                    return;
                                }
                                if (mouse.button === Qt.MiddleButton && taskButton.modelData.entry) {
                                    Launches.record(taskButton.modelData.entry.id);
                                    taskButton.modelData.entry.execute();
                                    return;
                                }
                                root.startMenuOpen = false;
                                root.taskMenuGroup = null;
                                if (taskButton.grouped) {
                                    if (root.popupGroup && root.popupGroup.key === taskButton.modelData.key) {
                                        root.popupGroup = null;
                                    } else {
                                        Panels.close();
                                        root.popupX = taskButton.mapToItem(null, 0, 0).x;
                                        root.popupGroup = taskButton.modelData;
                                    }
                                    return;
                                }
                                root.popupGroup = null;
                                const win = taskButton.modelData.windows[0];
                                if (!win)
                                    return;
                                if (win.activated)
                                    I3.dispatch("move scratchpad");
                                else
                                    Windows.raise(win);
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: trayArea

            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: trayRow.implicitWidth + 18
            gradient: Gradient {
                GradientStop { position: 0.0; color: root.pal.trayTop }
                GradientStop { position: 0.45; color: root.pal.trayMid }
                GradientStop { position: 1.0; color: root.pal.trayEdge }
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: root.pal.trayEdge
            }

            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 1
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 1
                color: Qt.rgba(1, 1, 1, 0.25)
            }

            Row {
                id: trayRow

                anchors.centerIn: parent
                spacing: 6

                Rectangle {
                    visible: SystemTray.items.values.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    radius: 8
                    color: trayChevronHit.containsMouse ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.18)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.35)

                    Text {
                        anchors.centerIn: parent
                        text: root.trayExpanded ? "›" : "‹"
                        color: "#ffffff"
                        font.pixelSize: 11
                        font.bold: true
                    }

                    MouseArea {
                        id: trayChevronHit

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.trayExpanded = !root.trayExpanded
                    }
                }

                Repeater {
                    model: root.trayExpanded ? SystemTray.items : []

                    TrayTile {
                        anchors.verticalCenter: parent.verticalCenter
                        host: root
                        width: 22
                        height: 22
                    }
                }

                Rectangle {
                    visible: Record.active
                    anchors.verticalCenter: parent.verticalCenter
                    width: recRow.implicitWidth + 8
                    height: 20
                    radius: 2
                    color: "#c42b1c"

                    Row {
                        id: recRow

                        anchors.centerIn: parent
                        spacing: 3

                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            name: "stop_circle"
                            size: 14
                            fill: 1
                            color: "#ffffff"
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Record.elapsed
                            color: "#ffffff"
                            font.family: Theme.font.mono
                            font.pixelSize: 10
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Record.stop()
                    }
                }

                Rectangle {
                    visible: Keyboard.known && Keyboard.names.length > 1
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(22, langText.implicitWidth + 8)
                    height: 18
                    radius: 2
                    color: langHit.containsMouse ? "#2e64c7" : "#184196"
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.3)

                    Text {
                        id: langText

                        anchors.centerIn: parent
                        text: Keyboard.short
                        color: "#ffffff"
                        font.family: Theme.font.sans
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        id: langHit

                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => mouse.button === Qt.RightButton ? Keyboard.next() : Panels.toggle("layouts")
                    }
                }

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20

                    Icon {
                        anchors.centerIn: parent
                        name: Net.icon
                        size: 16
                        fill: Net.online ? 1 : 0
                        color: Net.online ? "#ffffff" : Qt.rgba(1, 1, 1, 0.65)
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => mouse.button === Qt.RightButton ? Net.toggleWifi() : Panels.toggle("wifi")
                    }
                }

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20

                    Icon {
                        anchors.centerIn: parent
                        name: Audio.icon
                        size: 16
                        fill: 1
                        color: Audio.muted ? Qt.rgba(1, 1, 1, 0.6) : "#ffffff"
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => mouse.button === Qt.LeftButton ? Panels.toggle("audio") : Audio.toggleMute()
                    }

                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: event => Audio.step(event.angleDelta.y > 0 ? 0.05 : -0.05)
                    }
                }

                Item {
                    visible: Power.present
                    anchors.verticalCenter: parent.verticalCenter
                    width: 20
                    height: 20

                    Icon {
                        anchors.centerIn: parent
                        name: Power.icon
                        size: 16
                        rotation: 90
                        fill: 1
                        color: Power.low ? "#ffd54f" : "#ffffff"
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => mouse.button === Qt.RightButton ? Power.cycleProfile() : Panels.toggle("battery")
                    }
                }

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: clockRow.implicitWidth + 4
                    height: root.barHeight - 8

                    Row {
                        id: clockRow

                        anchors.centerIn: parent
                        spacing: 4

                        Rectangle {
                            visible: Notifs.unread > 0 && !Settings.dnd
                            anchors.verticalCenter: parent.verticalCenter
                            width: 7
                            height: 7
                            radius: 4
                            color: "#ffd54f"
                            border.width: 1
                            border.color: "#8a5a00"
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Qt.formatDateTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                            color: "#ffffff"
                            font.family: Theme.font.sans
                            font.pixelSize: Math.round(12 * Theme.font.zoom)
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mouse => mouse.button === Qt.MiddleButton ? Settings.dnd = !Settings.dnd : Panels.toggle("center")
                    }
                }
            }
        }
    }

    LazyLoader {
        active: root.popupGroup !== null

        PanelWindow {
            id: groupWindow

            property int selected: 0

            screen: root.modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-xp-group"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            MouseArea {
                anchors.fill: parent
                onClicked: root.popupGroup = null
            }

            FocusScope {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: root.popupGroup = null
                Keys.onUpPressed: {
                    const n = (root.popupGroup?.windows.length ?? 0) + 1;
                    groupWindow.selected = (groupWindow.selected + n - 1) % n;
                }
                Keys.onDownPressed: {
                    const n = (root.popupGroup?.windows.length ?? 0) + 1;
                    groupWindow.selected = (groupWindow.selected + 1) % n;
                }
                Keys.onReturnPressed: {
                    const list = root.popupGroup?.windows ?? [];
                    if (groupWindow.selected < list.length) {
                        const target = list[groupWindow.selected];
                        root.popupGroup = null;
                        Windows.raise(target);
                    } else {
                        for (const w of list)
                            w.close();
                        root.popupGroup = null;
                    }
                }

                Rectangle {
                    id: groupMenu

                    readonly property var list: root.popupGroup?.windows ?? []

                    x: Math.max(4, Math.min(parent.width - width - 4, root.popupX))
                    y: Theme.bottom ? parent.height - root.barHeight - height - 2 : root.barHeight + 2
                    width: 260
                    height: groupCol.implicitHeight + 8
                    color: root.pal.menuBg
                    border.width: 1
                    border.color: root.pal.menuBorder

                    Column {
                        id: groupCol

                        x: 3
                        y: 4
                        width: parent.width - 6
                        spacing: 1

                        Repeater {
                            model: groupMenu.list

                            Rectangle {
                                id: winRow

                                required property var modelData
                                required property int index
                                readonly property bool hi: groupWindow.selected === index || winHit.containsMouse

                                width: parent.width
                                height: 26
                                color: hi ? root.pal.selectBg : "transparent"

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 26
                                    spacing: 6

                                    IconImage {
                                        anchors.verticalCenter: parent.verticalCenter
                                        implicitSize: 16
                                        asynchronous: true
                                        source: Quickshell.iconPath(root.popupGroup?.icon ?? "", "application-x-executable")
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 22
                                        text: winRow.modelData.title || root.popupGroup?.name || "Window"
                                        elide: Text.ElideRight
                                        color: winRow.hi ? root.pal.selectText : root.pal.leftText
                                        font.family: Theme.font.sans
                                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                                        font.bold: winRow.modelData.activated
                                    }
                                }

                                MouseArea {
                                    id: winHit

                                    anchors.fill: parent
                                    anchors.rightMargin: 24
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: groupWindow.selected = winRow.index
                                    onClicked: {
                                        const target = winRow.modelData;
                                        root.popupGroup = null;
                                        Windows.raise(target);
                                    }
                                }

                                Rectangle {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 3
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 20
                                    height: 20
                                    radius: 2
                                    color: closeWinHit.containsMouse ? "#d84327" : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: "×"
                                        color: closeWinHit.containsMouse || winRow.hi ? "#ffffff" : root.pal.leftSub
                                        font.pixelSize: 13
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: closeWinHit

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            winRow.modelData.close();
                                            root.popupGroup = null;
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width - 8
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 1
                            color: root.pal.divider
                        }

                        Rectangle {
                            readonly property bool hi: groupWindow.selected === groupMenu.list.length || closeAllHit.containsMouse

                            width: parent.width
                            height: 26
                            color: hi ? root.pal.selectBg : "transparent"

                            Text {
                                x: 28
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Close Group"
                                color: parent.hi ? root.pal.selectText : root.pal.leftText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                            }

                            MouseArea {
                                id: closeAllHit

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: groupWindow.selected = groupMenu.list.length
                                onClicked: {
                                    for (const w of groupMenu.list)
                                        w.close();
                                    root.popupGroup = null;
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    LazyLoader {
        active: root.startMenuOpen || root.taskMenuGroup !== null

        PanelWindow {
            screen: root.modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-xp-menu"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            MouseArea {
                anchors.fill: parent
                onClicked: root.closeMenus()
            }

            FocusScope {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: root.closeMenus()

                Rectangle {
                    readonly property var actions: root.startMenuOpen ? [
                        { label: "Open Personal Folder", run: () => Quickshell.execDetached(["igris", "reveal", Places.home]) },
                        { label: "Control Panel", run: () => Panels.settings("home") },
                        { label: "Task Manager", run: () => Panels.toggle("taskmgr") },
                        { label: "Run...", run: () => Panels.toggle("run") },
                        { label: "Properties", run: () => Panels.settings("personalization") }
                    ] : [
                        {
                            label: "Restore / Focus",
                            run: () => {
                                const w = root.taskMenuGroup?.windows[0];
                                if (w)
                                    Windows.raise(w);
                            }
                        },
                        {
                            label: "Minimize",
                            run: () => {
                                const w = root.taskMenuGroup?.windows[0];
                                if (w) {
                                    Windows.raise(w);
                                    I3.dispatch("move scratchpad");
                                }
                            }
                        },
                        {
                            label: root.taskMenuGroup && root.taskMenuGroup.count > 1 ? "Close Group" : "Close",
                            run: () => {
                                for (const w of root.taskMenuGroup?.windows ?? [])
                                    w.close();
                            }
                        }
                    ]

                    x: Math.max(4, Math.min(parent.width - width - 4, root.startMenuOpen ? 4 : root.taskMenuX))
                    y: Theme.bottom ? parent.height - root.barHeight - height - 2 : root.barHeight + 2
                    width: 184
                    height: ctxCol.implicitHeight + 8
                    color: root.pal.menuBg
                    border.width: 1
                    border.color: root.pal.menuBorder

                    Column {
                        id: ctxCol

                        x: 3
                        y: 4
                        width: parent.width - 6
                        spacing: 1

                        Repeater {
                            model: parent.parent.actions

                            Rectangle {
                                id: ctxRow

                                required property var modelData

                                width: parent.width
                                height: 24
                                color: ctxHit.containsMouse ? root.pal.selectBg : "transparent"

                                Text {
                                    x: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: ctxRow.modelData.label
                                    color: ctxHit.containsMouse ? root.pal.selectText : root.pal.leftText
                                    font.family: Theme.font.sans
                                    font.pixelSize: Math.round(12 * Theme.font.zoom)
                                }

                                MouseArea {
                                    id: ctxHit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        const fn = ctxRow.modelData.run;
                                        root.closeMenus();
                                        fn();
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
