import QtQuick
import qs.services

Item {
    id: root
    required property var host
    property alias viewport: content
    readonly property bool narrow: width < 690
    property bool expanded: false
    readonly property bool showTree: !narrow || expanded
    readonly property string pageTitle: host.current?.name ?? "Settings"
    readonly property string title: host.sub || pageTitle
    readonly property var icons: ({
        home: "control", multitasking: "taskbar", clipboard: "documents", network: "network",
        bluetooth: "mouse", sound: "sound", themes: "themes", personalization: "desktop",
        display: "computer", accounts: "users", time: "time", power: "power",
        notifications: "sound", apps: "programs", weather: "globe", storage: "folder",
        access: "access", privacy: "lock", update: "settings", about: "computer"
    })
    readonly property var tabs: {
        const groups = [
            [["home", "General"], ["about", "System"], ["storage", "Storage"], ["update", "Update"]],
            [["multitasking", "Windows"], ["clipboard", "Clipboard"], ["notifications", "Notifications"]],
            [["network", "General"], ["network/VPN", "VPN"], ["network/Proxy", "Proxy"],
                ["network/Mobile hotspot", "Hotspot"], ["network/Advanced network settings", "Advanced"]],
            [["bluetooth", "Devices"], ["bluetooth/Mouse", "Mouse"], ["bluetooth/Printers & scanners", "Printers"], ["sound", "Sound"]],
            [["themes", "Themes"], ["personalization", "Background"], ["personalization/Colors", "Colors"],
                ["personalization/Fonts", "Fonts"], ["display", "Display"]],
            [["accounts", "Accounts"], ["privacy", "Privacy"], ["access", "Accessibility"]],
            [["time", "Date and Time"], ["power", "Power"], ["weather", "Weather"]],
            [["apps", "General"], ["apps/Installed apps", "Installed"], ["apps/Default apps", "Defaults"], ["apps/Startup", "Startup"]]
        ];
        const group = groups.find(g => g.some(t => t[0] === host.page));
        if (group?.some(t => t[0] === host.path))
            return group;
        return host.sub ? [[host.page, pageTitle], [host.path, host.sub]] : [[host.page, pageTitle]];
    }
    readonly property int activeTab: tabs.findIndex(tab => tab[0] === host.path)

    anchors.fill: parent

    function icon(key) {
        return icons[key.split("/")[0]] ?? "control";
    }

    function focusSearch() {
        expanded = true;
        search.forceActiveFocus();
        search.selectAll();
    }

    function resetSearch() {
        search.clear();
        host.query = "";
        expanded = false;
    }

    function select(path) {
        resetSearch();
        host.visit(path);
        if (narrow)
            tabBar.forceActiveFocus();
        else
            tree.forceActiveFocus();
    }

    function goBack() {
        resetSearch();
        if (host.canGoBack)
            host.back();
    }

    function stepTab(by) {
        select(tabs[(activeTab + by + tabs.length) % tabs.length][0]);
        tabBar.forceActiveFocus();
    }

    function highlight() {
        tree.currentIndex = host.query ? (host.shown.length ? 0 : -1) : host.shown.findIndex(item => item.key === host.page);
        if (tree.currentIndex >= 0)
            tree.positionViewAtIndex(tree.currentIndex, ListView.Contain);
    }

    Connections {
        target: root.host
        function onPageChanged() { Qt.callLater(root.highlight); }
        function onShownChanged() { Qt.callLater(root.highlight); }
    }

    Component.onCompleted: Qt.callLater(highlight)
    Keys.onEscapePressed: {
        if (host.query || (narrow && expanded))
            resetSearch();
        else
            Panels.close();
    }

    Bevel { anchors.fill: parent }
    MouseArea { anchors.fill: parent }

    Rectangle {
        id: caption
        x: 3
        y: 3
        width: parent.width - 6
        height: 18
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#0a246a" }
            GradientStop { position: 1; color: "#a6caf0" }
        }
        MouseArea {
            anchors.fill: parent
            onDoubleClicked: root.host.max = !root.host.max
        }
        ClassicIcon { x: 2; y: 1; icon: root.icon(root.host.page) }
        ClassicText {
            x: 21
            height: parent.height
            width: parent.width - x - 44
            elide: Text.ElideRight
            text: root.title + " Properties"
            color: "white"
            font.bold: true
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 2
            y: 2
            spacing: 2
            ClassicButton {
                width: 16
                height: 14
                activeFocusOnTab: false
                Accessible.name: root.host.max ? "Restore" : "Maximize"
                onClicked: root.host.max = !root.host.max
                Repeater {
                    model: root.host.max ? 2 : 1
                    Rectangle {
                        required property int index
                        width: root.host.max ? 7 : 9
                        height: root.host.max ? 6 : 8
                        x: root.host.max ? 6 - index * 3 : 3
                        y: root.host.max ? 3 + index * 2 : 3
                        color: "#d4d0c8"
                        border.color: "black"
                        Rectangle { width: parent.width; height: 2; color: "black" }
                    }
                }
            }
            ClassicButton {
                width: 16
                height: 14
                activeFocusOnTab: false
                Accessible.name: "Close"
                text: "×"
                onClicked: Panels.close()
            }
        }
    }

    Row {
        id: tools
        x: 7
        y: 26
        spacing: 5
        Bevel { width: 3; height: 23; thin: true }
        ClassicButton {
            text: "Back"
            width: 52
            enabled: root.host.canGoBack
            onClicked: root.goBack()
        }
        ClassicButton {
            text: "Control Panel"
            width: 106
            icon: "control"
            onClicked: {
                root.resetSearch();
                Panels.open = "preferences";
            }
        }
        ClassicButton {
            visible: root.narrow
            text: "Folders"
            chosen: root.expanded
            width: 58
            onClicked: {
                root.expanded = !root.expanded;
                if (root.expanded)
                    tree.forceActiveFocus();
            }
        }
    }

    Row {
        id: finder
        y: tools.y
        anchors.right: parent.right
        anchors.rightMargin: 8
        spacing: 5
        ClassicText {
            visible: root.width >= 520
            height: 23
            text: "Find:"
        }
        Bevel {
            sunken: true
            face: "white"
            height: 23
            width: Math.min(226, Math.max(50, root.width - tools.width - 110))
            ClassicIcon { x: 4; y: 3; icon: "search" }
            TextInput {
                id: search
                x: 23
                width: parent.width - x - 5
                anchors.verticalCenter: parent.verticalCenter
                clip: true
                color: "black"
                font.family: "Liberation Sans"
                font.pixelSize: 12
                selectionColor: "#0a246a"
                selectedTextColor: "white"
                Accessible.name: "Find a setting"
                onTextEdited: {
                    root.host.query = text.trim();
                    root.expanded = true;
                }
                Keys.onEscapePressed: {
                    if (text || root.expanded)
                        root.resetSearch();
                    else
                        Panels.close();
                }
                Keys.onDownPressed: tree.incrementCurrentIndex()
                Keys.onUpPressed: tree.decrementCurrentIndex()
                onAccepted: tree.activate()
            }
        }
        ClassicButton {
            text: "Clear"
            width: 48
            enabled: !!search.text
            onClicked: {
                root.resetSearch();
                search.forceActiveFocus();
            }
        }
    }

    Bevel {
        x: 4
        y: 53
        width: parent.width - 8
        height: 2
        thin: true
        sunken: true
    }

    MouseArea {
        visible: root.narrow && root.expanded
        x: 5
        y: 57
        width: parent.width - 10
        height: parent.height - y
        z: 1
        onClicked: root.resetSearch()
    }

    Bevel {
        id: folders
        visible: root.showTree
        x: 7
        y: 60
        width: root.narrow ? Math.min(245, parent.width - 14) : 187
        height: parent.height - y - 31
        sunken: true
        face: "white"
        z: 2

        ListView {
            id: tree
            anchors.fill: parent
            anchors.margins: 2
            anchors.rightMargin: treeScroll.visible ? 18 : 2
            activeFocusOnTab: true
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.host.shown
            keyNavigationEnabled: false

            function activate() {
                const item = root.host.shown[currentIndex];
                if (item)
                    root.select(item.key);
            }

            function step(by) {
                const next = Math.max(0, Math.min(count - 1, currentIndex + by));
                if (count && next !== currentIndex) {
                    currentIndex = next;
                    if (!root.host.query)
                        root.host.visit(root.host.shown[next].key);
                }
            }

            Keys.onDownPressed: step(1)
            Keys.onUpPressed: step(-1)
            Keys.onPressed: event => {
                const rows = Math.max(1, Math.floor(height / 22));
                switch (event.key) {
                case Qt.Key_Home: step(-count); break;
                case Qt.Key_End: step(count); break;
                case Qt.Key_PageUp: step(-rows); break;
                case Qt.Key_PageDown: step(rows); break;
                default: return;
                }
                event.accepted = true;
            }
            Keys.onReturnPressed: activate()
            Keys.onEnterPressed: activate()
            Keys.onRightPressed: {
                if (root.narrow)
                    root.expanded = false;
                tabBar.forceActiveFocus();
            }
            KeyNavigation.tab: tabBar

            ClassicText {
                visible: !tree.count
                x: 9
                y: 6
                text: "No settings found."
            }

            delegate: Item {
                id: entry
                required property int index
                required property var modelData
                width: tree.width
                height: 22
                ClassicIcon {
                    x: 4
                    y: 3
                    icon: root.icon(entry.modelData.key)
                }
                Rectangle {
                    x: 23
                    y: 2
                    height: 18
                    width: Math.min(entry.width - x - 2, label.implicitWidth + 6)
                    color: entry.ListView.isCurrentItem ? "#0a246a" : hit.containsMouse ? "#dce9f7" : "white"
                    ClassicText {
                        id: label
                        anchors.fill: parent
                        anchors.leftMargin: 3
                        anchors.rightMargin: 3
                        color: entry.ListView.isCurrentItem ? "white" : "black"
                        text: entry.modelData.name
                        elide: Text.ElideRight
                    }
                }
                MouseArea {
                    id: hit
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.select(entry.modelData.key)
                }
            }
        }

        ClassicScroll {
            id: treeScroll
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.margins: 2
            view: tree
        }
    }

    Item {
        id: sheet
        x: root.narrow ? 7 : folders.x + folders.width + 7
        y: folders.y
        width: root.width - x - 7
        height: folders.height

        Bevel {
            anchors.fill: parent
            anchors.topMargin: 21
            Item {
                id: content
                anchors.fill: parent
                anchors.margins: 9
                anchors.rightMargin: bodyScroll.visible ? 24 : 9
            }
            ClassicScroll {
                id: bodyScroll
                view: content.children[0] ?? null
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                anchors.margins: 3
            }
        }

        Row {
            id: tabBar
            activeFocusOnTab: true
            Keys.onLeftPressed: root.stepTab(-1)
            Keys.onRightPressed: root.stepTab(1)
            Repeater {
                model: root.tabs
                Item {
                    id: tab
                    required property int index
                    required property var modelData
                    readonly property bool current: index === root.activeTab
                    width: Math.min(Math.floor((sheet.width - 4) / root.tabs.length), Math.max(63, name.implicitWidth + 20))
                    height: 23
                    z: current ? 1 : 0
                    Bevel {
                        x: tab.current ? 0 : 2
                        y: tab.current ? 0 : 3
                        width: tab.width + (tab.current ? 4 : 0)
                        height: tab.height - y
                        Rectangle {
                            visible: tab.current
                            x: 2
                            y: parent.height - 3
                            width: parent.width - 4
                            height: 4
                            color: "#d4d0c8"
                        }
                        ClassicText {
                            id: name
                            anchors.fill: parent
                            anchors.leftMargin: 4
                            anchors.rightMargin: 4
                            text: tab.modelData[1]
                            horizontalAlignment: Text.AlignHCenter
                            font.underline: tab.current && tabBar.activeFocus
                            elide: Text.ElideRight
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.select(tab.modelData[0]);
                                tabBar.forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }
    }

    Bevel {
        x: 5
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 4
        height: 21
        width: parent.width - 10
        thin: true
        sunken: true
        ClassicText {
            x: 5
            height: parent.height
            width: parent.width - 10
            elide: Text.ElideRight
            text: root.host.query ? tree.count + (tree.count === 1 ? " match" : " matches") : "Control Panel   \\   " + root.pageTitle + (root.host.sub ? "   \\   " + root.host.sub : "")
        }
    }
}
