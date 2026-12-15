import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services
import qs.modules.preferences as Pages

Overlay {
    name: "preferences"

    content: FocusScope {
        focus: true

        Panel {
            id: window

            objectName: "host"
            property bool expanded: false
            property var history: []
            property int position: -1
            readonly property string path: history[position] ?? "appearance"
            readonly property string page: path.split("/")[0]
            readonly property string sub: path.split("/")[1] ?? ""
            readonly property var current: Mac.catalog.find(p => p.path === path)
            readonly property var results: Mac.results(find.text)
            readonly property bool glass: Theme.glass
            readonly property int stride: Math.max(32, Theme.font.body + 16)
            readonly property real reserve: !Mac.showDock ? 0 : Math.min(90, parent.height * 0.15)

            function navigate(value) {
                const target = Mac.route(value);
                if (target !== path || !history.length) {
                    history = history.slice(0, position + 1).concat([target]);
                    position = history.length - 1;
                }
                find.clear();
                forceActiveFocus();
                reveal();
            }

            function reveal() {
                const index = results.findIndex(p => p.path === path || p.key === page);
                sidebar.currentIndex = index;
                if (index >= 0) {
                    if (index * stride < sidebar.height && !find.text)
                        sidebar.positionViewAtBeginning();
                    else
                        sidebar.positionViewAtIndex(index, ListView.Contain);
                }
            }

            function travel(by) {
                if (!history[position + by])
                    return;
                position += by;
                find.clear();
                forceActiveFocus();
                reveal();
            }

            function step(by) {
                const item = results[Math.max(0, Math.min(results.length - 1, sidebar.currentIndex + by))];
                if (item)
                    navigate(item.path);
            }

            function follow() {
                navigate(Panels.page || Mac.minimized || "appearance");
                Panels.page = "";
                Mac.minimized = "";
            }

            Component.onCompleted: follow()
            onPathChanged: {
                body.cancelFlick();
                body.contentY = 0;
            }

            Connections {
                target: window.Window.window
                function onActiveFocusItemChanged() {
                    if (!window || !stack || !body)
                        return;
                    const item = window.Window.window?.activeFocusItem;
                    for (let node = item; node; node = node.parent) {
                        if (node !== stack)
                            continue;
                        const y = item.mapToItem(stack, 0, 0).y;
                        if (y < body.contentY)
                            body.contentY = Math.max(0, y - 10);
                        else if (y + item.height > body.contentY + body.height)
                            body.contentY = Math.min(body.contentHeight - body.height, y + item.height + 10 - body.height);
                        break;
                    }
                }
            }
            Connections {
                target: Panels
                function onPageChanged() {
                    if (Panels.page && Panels.open === "preferences")
                        window.follow();
                }
                function onOpenChanged() {
                    if (Panels.open === "preferences")
                        window.follow();
                }
            }

            anchors.centerIn: parent
            anchors.verticalCenterOffset: -reserve / 2
            width: expanded ? parent.width : Math.min(parent.width, grip.preferredWidth)
            height: expanded ? parent.height - reserve : Math.min(parent.height - reserve, grip.preferredHeight)

            ResizeGrip {
                id: grip
                panelKey: "preferences"
                visible: !window.expanded
                initialWidth: Math.max(828, 58 * Theme.font.body)
                initialHeight: 652
            }

            color: Theme.macSurface
            border.color: glass ? "#55ffffff" : Theme.stroke
            radius: glass ? 26 : 19
            focus: true
            Keys.onUpPressed: step(-1)
            Keys.onDownPressed: step(1)
            Keys.onPressed: event => {
                if (event.matches(StandardKey.Find)) {
                    find.forceActiveFocus();
                    find.selectAll();
                } else if (event.key === Qt.Key_Left && event.modifiers & Qt.AltModifier)
                    travel(-1);
                else if (event.key === Qt.Key_Right && event.modifiers & Qt.AltModifier)
                    travel(1);
                else if (event.key === Qt.Key_Escape && sub)
                    navigate(page);
                else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)
                    body.contentY = Math.max(0, Math.min(body.contentHeight - body.height, body.contentY + (event.key === Qt.Key_PageDown ? 1 : -1) * body.height * 0.88));
                else
                    return;
                event.accepted = true;
            }

            Rectangle {
                id: rail

                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.margins: 6
                width: Math.min(window.width * 0.3, Math.max(218, Theme.font.body * 16))
                radius: window.radius - 5
                color: Theme.alpha(Theme.c.onSurface, window.glass ? 0.08 : 0.05)
                border.color: window.glass ? "#33ffffff" : "transparent"

                Row {
                    id: lights
                    x: 14
                    y: 13
                    spacing: 8
                    Repeater {
                        model: [["#ff5f57", "close", "Close"], ["#febc2e", "remove", "Minimize"], ["#28c840", "open_in_full", "Zoom"]]
                        Rectangle {
                            required property var modelData
                            required property int index
                            width: 13
                            height: width
                            radius: width / 2
                            color: modelData[0]
                            Accessible.name: modelData[2]
                            Accessible.role: Accessible.Button
                            Icon {
                                anchors.centerIn: parent
                                name: parent.modelData[1]
                                size: 10
                                color: "#80000000"
                                visible: light.containsMouse
                            }
                            MouseArea {
                                id: light
                                anchors.fill: parent
                                anchors.margins: -3
                                hoverEnabled: true
                                onClicked: {
                                    if (parent.index === 2)
                                        window.expanded = !window.expanded;
                                    else {
                                        Mac.minimized = parent.index === 1 ? window.path : "";
                                        Panels.close();
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    id: search
                    x: 10
                    y: 42
                    width: parent.width - 20
                    height: Math.max(29, Theme.font.body + 14)
                    radius: height / 2
                    color: Theme.alpha(Theme.c.onSurface, 0.055)
                    border.width: find.activeFocus ? 2 : 1
                    border.color: find.activeFocus ? Theme.macAccent : Theme.stroke
                    Icon {
                        x: 9
                        anchors.verticalCenter: parent.verticalCenter
                        name: "search"
                        size: 16
                        color: Theme.c.onSurfaceVariant
                    }
                    TextInput {
                        id: find
                        x: 30
                        width: parent.width - 55
                        anchors.verticalCenter: parent.verticalCenter
                        clip: true
                        selectByMouse: true
                        color: Theme.c.onSurface
                        font.family: Theme.font.sans
                        font.pixelSize: Theme.font.body
                        onTextChanged: {
                            sidebar.currentIndex = 0;
                            sidebar.positionViewAtBeginning();
                            if (!text) Qt.callLater(window.reveal);
                        }
                        Keys.onDownPressed: sidebar.incrementCurrentIndex()
                        Keys.onUpPressed: sidebar.decrementCurrentIndex()
                        onAccepted: {
                            const selected = window.results[sidebar.currentIndex];
                            if (selected)
                                window.navigate(selected.path);
                        }
                        Keys.onEscapePressed: {
                            clear();
                            window.forceActiveFocus();
                            window.reveal();
                        }
                        Label {
                            visible: !find.text
                            text: "Search"
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                    Button {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        visible: !!find.text
                        icon: "cancel"
                        iconSize: 14
                        width: 26
                        height: 26
                        onClicked: find.clear()
                    }
                }

                Rectangle {
                    id: account
                    x: 8
                    y: search.y + search.height + 6
                    width: parent.width - 16
                    height: find.text || window.height < 450 ? 0 : Math.max(55, 2 * Theme.font.body + 14)
                    visible: height > 0
                    radius: 12
                    color: user.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.065) : "transparent"
                    Avatar { x: 6; size: 39; anchors.verticalCenter: parent.verticalCenter }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        x: 54
                        width: parent.width - 60
                        Label { width: parent.width; text: Quickshell.env("USER") || "User"; font.weight: Font.DemiBold }
                        Label { width: parent.width; text: "Local account"; font.pixelSize: Theme.font.small; color: Theme.c.onSurfaceVariant }
                    }
                    MouseArea {
                        id: user
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: window.navigate("accounts")
                    }
                }

                ListView {
                    id: sidebar
                    x: 8
                    y: account.y + account.height + 4
                    width: parent.width - 16
                    height: Math.max(0, Math.floor((rail.height - y - 4) / window.stride) * window.stride - 2)
                    model: window.results
                    clip: true
                    spacing: 2
                    snapMode: ListView.SnapToItem
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0
                    onHeightChanged: if (!find.text) Qt.callLater(window.reveal)
                    delegate: Rectangle {
                        id: row
                        required property var modelData
                        readonly property bool selected: ListView.isCurrentItem
                        width: sidebar.width
                        height: window.stride - 2
                        radius: window.glass ? height / 2 : 9
                        color: selected ? Theme.macAccent : hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"
                        Rectangle {
                            x: 7
                            anchors.verticalCenter: parent.verticalCenter
                            width: 21
                            height: 21
                            radius: 6
                            color: row.modelData.color
                            Icon { anchors.centerIn: parent; name: row.modelData.icon; color: "white"; size: 15; fill: 1 }
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            x: 36
                            width: parent.width - x - 6
                            text: row.modelData.name
                            color: row.selected ? Theme.macInk : Theme.c.onSurface
                            font.weight: row.selected ? Font.DemiBold : Font.Normal
                        }
                        MouseArea {
                            id: hit
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: window.navigate(row.modelData.path)
                        }
                    }
                    Label {
                        visible: !sidebar.count
                        width: parent.width
                        text: "No settings found"
                        horizontalAlignment: Text.AlignHCenter
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }

            Row {
                id: header
                x: rail.x + rail.width + 14
                y: 12
                spacing: 3
                Button {
                    icon: "chevron_left"
                    enabled: window.position > 0
                    opacity: enabled ? 1 : 0.35
                    onClicked: window.travel(-1)
                }
                Button {
                    icon: "chevron_right"
                    enabled: window.position + 1 < window.history.length
                    opacity: enabled ? 1 : 0.35
                    onClicked: window.travel(1)
                }
                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    leftPadding: 7
                    width: window.width - header.x - 100
                    font.pixelSize: Theme.font.title
                    font.weight: Font.DemiBold
                    text: window.current?.name ?? ""
                }
            }

            Flickable {
                id: body
                anchors.top: header.bottom
                anchors.topMargin: 12
                anchors.left: rail.right
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 20
                contentHeight: stack.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: stack
                    width: parent.width
                    spacing: 9

                    component Page: Loader {
                        required property string key
                        readonly property bool selected: key === window.page || key === window.path
                        width: stack.width
                        active: false
                        visible: selected
                        onVisibleChanged: if (visible) active = true
                        Component.onCompleted: if (visible) active = true
                    }

                    Page { key: "appearance"; sourceComponent: Appearance { onNavigate: path => window.navigate(path) } }
                    Page { key: "home"; sourceComponent: General {} }
                    Page { key: "multitasking"; sourceComponent: Desktop {} }
                    Page { key: "themes"; sourceComponent: Profiles {} }
                    Page { key: "personalization"; visible: window.path === key; sourceComponent: Wallpaper {} }
                    Page { key: "personalization/Lock screen"; sourceComponent: Pages.LockPage {} }
                    Page { key: "personalization/Fonts"; sourceComponent: Pages.FontsPage {} }
                    Page { key: "network"; sourceComponent: Pages.Network {
                        sub: window.page === "network" ? window.sub : ""
                        onOpened: name => window.navigate("network/" + name)
                    } }
                    Page { key: "bluetooth"; visible: window.path === key; sourceComponent: Pages.Home { page: "bluetooth" } }
                    Page { key: "bluetooth"; sourceComponent: Pages.Devices {
                        sub: window.page === "bluetooth" ? window.sub : ""
                        onOpened: name => window.navigate("bluetooth/" + name)
                    } }
                    Page { key: "sound"; sourceComponent: Pages.Home { page: "sound" } }
                    Page { key: "display"; sourceComponent: Pages.Screens {} }
                    Page { key: "display"; sourceComponent: Pages.NightPage {} }
                    Page { key: "time"; sourceComponent: Pages.ClockPage {} }
                    Page { key: "time"; sourceComponent: Pages.Language {} }
                    Page { key: "power"; sourceComponent: Pages.PowerPage {} }
                    Page { key: "notifications"; sourceComponent: Pages.AlertsPage {} }
                    Page { key: "accounts"; sourceComponent: Pages.Accounts {} }
                    Page { key: "access"; sourceComponent: Pages.Access {} }
                    Page { key: "privacy"; sourceComponent: Pages.Privacy {} }
                    Page { key: "update"; sourceComponent: Pages.Updates {} }
                    Page { key: "apps"; sourceComponent: Pages.Apps {
                        sub: window.page === "apps" ? window.sub : ""
                        onOpened: name => window.navigate("apps/" + name)
                    } }
                    Page { key: "apps"; visible: window.path === key; sourceComponent: Pages.ResultLimit {} }
                    Page { key: "clipboard"; sourceComponent: Pages.ClipboardPage {} }
                    Page { key: "weather"; sourceComponent: Pages.WeatherPage {} }
                    Page { key: "storage"; sourceComponent: Pages.Storage {} }
                    Page { key: "about"; sourceComponent: Pages.AboutPage {} }
                }
            }

            Rectangle {
                x: parent.width - 12
                y: body.y + body.visibleArea.yPosition * body.height
                width: 4
                radius: 2
                height: body.visibleArea.heightRatio * body.height
                visible: body.contentHeight > body.height
                color: Theme.alpha(Theme.c.onSurface, body.moving ? 0.4 : 0.18)
            }
        }
    }
}
