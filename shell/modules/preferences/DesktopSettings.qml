import QtQuick
import qs.theme
import qs.services
import qs.components

Rectangle {
    id: root

    required property var host
    readonly property alias viewport: contents
    readonly property bool narrow: width < 680
    readonly property int sidebar: narrow ? 0 : Math.min(264, width * 0.32)
    readonly property int header: Theme.gnome ? 54 : 45
    property bool browsing: false
    readonly property bool listOpen: !narrow || browsing
    readonly property var groups: Theme.gnome ? [
        ["", "network", "bluetooth", "display", "sound", "power"],
        ["", "multitasking", "personalization", "themes", "apps", "notifications", "clipboard"],
        ["", "accounts", "access", "privacy", "time", "storage", "weather", "update", "about", "home"]
    ] : [
        ["Workspace", "home", "personalization", "themes", "multitasking", "notifications", "clipboard"],
        ["Hardware", "display", "sound", "bluetooth", "power", "network"],
        ["System", "accounts", "apps", "access", "privacy", "time", "storage", "weather", "update", "about"]
    ]
    readonly property var titles: ({
        home: Theme.plasma ? "Quick Settings" : "Overview",
        network: Theme.gnome ? "Network" : "Connections",
        bluetooth: "Bluetooth & Devices",
        personalization: Theme.gnome ? "Appearance" : "Colors & Themes",
        themes: "Desktop Profiles",
        display: Theme.gnome ? "Displays" : "Display Configuration",
        sound: Theme.gnome ? "Sound" : "Audio",
        power: Theme.gnome ? "Power" : "Power Management",
        accounts: "Users",
        time: "Date & Time",
        privacy: "Privacy & Security",
        update: "Software Update",
        about: Theme.gnome ? "About" : "About This System"
    })
    readonly property var items: {
        if (search.text.trim())
            return host.shown;
        const output = [];
        for (const group of groups) {
            for (const key of group.slice(1)) {
                const page = host.pages.find(p => p.key === key);
                if (page)
                    output.push({ key, icon: page.icon, name: titles[key] ?? page.name, section: key === group[1] ? group[0] : undefined });
            }
        }
        return output;
    }
    readonly property string pageTitle: {
        if (host.page === "personalization" && host.sub === "Taskbar")
            return Theme.gnome || Theme.hypr ? "Top Bar" : "Plasma Panel";
        if (host.page === "personalization" && host.sub.startsWith("Start"))
            return Theme.hypr ? "Search modes" : Theme.gnome ? "Dash" : "Application Launcher";
        return host.sub || titles[host.page] || host.current?.name || "";
    }

    function focusSearch() {
        browsing = true;
        search.forceActiveFocus();
        search.selectAll();
    }

    function back() {
        if (narrow && browsing)
            browsing = false;
        else
            host.back();
    }

    function choose(index) {
        const entry = items[index];
        if (!entry)
            return;
        search.clear();
        browsing = false;
        host.visit(entry.key);
        host.forceActiveFocus();
        Qt.callLater(sync);
    }

    function sync() {
        if (search.text)
            return;
        pages.currentIndex = items.findIndex(p => p.key === host.page);
        if (pages.currentIndex >= 0)
            pages.positionViewAtIndex(pages.currentIndex, ListView.Contain);
    }

    Component.onCompleted: Qt.callLater(sync)
    Connections {
        target: root.host
        function onPageChanged() { Qt.callLater(root.sync); }
    }
    radius: Theme.hypr ? Theme.size.radius : Theme.gnome ? 14 : 6
    color: Theme.c.surface
    border.color: Theme.c.outlineVariant

    Rectangle {
        id: aside
        visible: root.listOpen
        x: 1
        y: 1
        width: root.narrow ? parent.width - 2 : root.sidebar
        height: parent.height - 2
        topLeftRadius: root.radius
        bottomLeftRadius: root.radius
        color: Theme.gnome ? Theme.c.surfaceContainerHigh : Theme.c.surfaceContainer

        Label {
            x: 18
            height: root.header
            text: Theme.hypr ? "Workspace" : Theme.gnome ? "Settings" : "System Settings"
            font.pixelSize: Theme.font.title
            font.bold: true
        }

        Button {
            visible: root.narrow
            x: parent.width - 42
            anchors.verticalCenter: parent.top
            anchors.verticalCenterOffset: root.header / 2
            icon: "close"
            onClicked: root.browsing = false
        }

        Rectangle {
            id: field
            x: 11
            y: root.header
            width: parent.width - 22
            height: 34
            radius: Theme.gnome ? 10 : 4
            color: Theme.c.surfaceContainerLowest
            border.width: search.activeFocus ? 2 : 1
            border.color: search.activeFocus ? Theme.c.primary : Theme.c.outlineVariant

            Icon {
                x: 9
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                color: Theme.c.onSurfaceVariant
            }

            TextInput {
                id: search
                x: 34
                width: parent.width - 46
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.c.onSurface
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body
                clip: true
                selectByMouse: true
                onTextChanged: {
                    root.host.query = text.trim();
                    pages.currentIndex = 0;
                    if (!text)
                        Qt.callLater(root.sync);
                }
                Keys.onDownPressed: pages.incrementCurrentIndex()
                Keys.onUpPressed: pages.decrementCurrentIndex()
                Keys.onEscapePressed: {
                    if (text)
                        clear();
                    else if (root.narrow)
                        root.browsing = false;
                    else
                        root.host.forceActiveFocus();
                }
                onAccepted: root.choose(pages.currentIndex)
                Label {
                    visible: !search.text && !search.preeditText
                    text: "Search settings"
                    color: Theme.c.onSurfaceVariant
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        ListView {
            id: pages

            anchors.top: field.bottom
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            x: 9
            width: parent.width - 18
            model: root.items
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            spacing: 2
            highlightMoveDuration: 0
            keyNavigationWraps: true
            activeFocusOnTab: true
            Keys.onReturnPressed: root.choose(currentIndex)
            Keys.onEnterPressed: root.choose(currentIndex)
            Label {
                visible: pages.count === 0
                text: "No results"
                anchors.centerIn: parent
            }

            delegate: Item {
                id: row

                required property int index
                required property var modelData
                readonly property bool chosen: ListView.isCurrentItem
                readonly property int before: modelData.section ? 31 : modelData.section === "" && index ? 14 : 0
                width: ListView.view.width
                height: before + Math.max(Theme.gnome ? 42 : 35, Theme.font.body + 18)

                Label {
                    visible: !!row.modelData.section
                    x: 10
                    height: row.before
                    text: row.modelData.section ?? ""
                    font.bold: true
                    color: Theme.c.onSurfaceVariant
                }
                Rectangle {
                    visible: Theme.gnome && row.before > 0
                    y: 6
                    width: parent.width - 18
                    x: 9
                    height: 1
                    color: Theme.c.outlineVariant
                }

                Rectangle {
                    y: row.before
                    width: parent.width
                    height: parent.height - y
                    radius: Theme.hypr ? Theme.size.control : Theme.gnome ? 9 : 4
                    color: row.chosen ? Theme.c.secondaryContainer : hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"
                    border.width: row.chosen && (Theme.plasma || pages.activeFocus) ? 1 : 0
                    border.color: Theme.c.primary

                    Icon {
                        x: 11
                        anchors.verticalCenter: parent.verticalCenter
                        name: row.modelData.icon
                        size: 19
                        color: Theme.plasma ? Theme.c.primary : Theme.c.onSurface
                    }
                    Label {
                        x: 41
                        width: parent.width - x - 6
                        height: parent.height
                        text: row.modelData.name
                        font.weight: row.chosen ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        id: hit
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.choose(row.index)
                    }
                }
            }
        }
    }

    Item {
        visible: !root.narrow || !root.browsing
        anchors.left: root.narrow ? parent.left : aside.right
        anchors.right: parent.right
        height: root.header
        MouseArea {
            anchors.fill: parent
            onDoubleClicked: root.host.max = !root.host.max
        }
        Button {
            x: 10
            visible: root.narrow || root.host.canGoBack
            icon: root.narrow ? "menu" : "arrow_back"
            anchors.verticalCenter: parent.verticalCenter
            onClicked: root.narrow ? root.browsing = true : root.back()
        }
        Label {
            anchors.centerIn: parent
            width: Math.max(1, parent.width - 180)
            horizontalAlignment: Text.AlignHCenter
            font.bold: true
            font.pixelSize: Theme.font.title
            text: root.pageTitle
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Button {
                visible: Theme.plasma
                icon: root.host.max ? "filter_none" : "crop_square"
                onClicked: root.host.max = !root.host.max
            }
            Button {
                icon: "close"
                iconSize: 16
                color: hovered ? Theme.alpha(Theme.c.onSurface, 0.2) : Theme.alpha(Theme.c.onSurface, 0.09)
                onClicked: Panels.close()
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.c.outlineVariant
        }
    }

    Item {
        id: contents
        visible: !root.narrow || !root.browsing
        x: root.sidebar + (parent.width - root.sidebar - width) / 2
        y: root.header + 18
        width: Math.min(740, parent.width - root.sidebar - 36)
        height: parent.height - y - 18
    }
}
