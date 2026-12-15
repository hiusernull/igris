import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services
import qs.modules.luna as XP
import qs.modules.classic as Classic
import "../../lib/winlayout.js" as Layout

Overlay {
    name: Theme.classic ? "properties" : "preferences"
    dim: !Theme.fluent

    content: FocusScope {
        focus: true

        Panel {
            id: window

            objectName: "host"
            readonly property bool desktop: Theme.gnome || Theme.plasma || Theme.hypr
            property string page: Theme.gnome ? "network" : Theme.plasma || Theme.fluent ? "home" : "themes"
            property string sub: ""

            property var history: []
            readonly property string path: page + (sub ? "/" + sub : "")
            readonly property bool canGoBack: history.length > 0 || sub !== "" || parentPage !== null || page !== "home"

            function visit(destination, remember = true) {
                const parts = destination.split("/");
                if (!pages.some(p => p.key === parts[0]))
                    return;
                if (remember && path !== destination)
                    history = history.concat([path]).slice(-40);
                page = parts[0];
                sub = parts[1] ?? "";
                body.contentY = 0;
            }

            function back() {
                if (history.length) {
                    const previous = history[history.length - 1];
                    history = history.slice(0, -1);
                    visit(previous, false);
                } else {
                    visit(sub ? page : parentPage?.key ?? "home", false);
                }
            }

            function follow() {
                const state = Panels.take("preferences");
                if (state) {
                    history = state.history;
                    max = state.max;
                    visit(state.path, false);
                }
                if (Panels.page) {
                    visit(Panels.page);
                    Panels.page = "";
                }
            }

            Component.onCompleted: follow()

            Connections {
                target: Panels

                function onPageChanged() {
                    if (Panels.page && Panels.open === (Theme.classic ? "properties" : "preferences"))
                        window.follow();
                }

                function onOpenChanged() {
                    if (Panels.open === (Theme.classic ? "properties" : "preferences"))
                        window.follow();
                }
            }
            property string query: ""
            property bool max: false
            readonly property bool wide: !desktop && !Theme.legacy && !Theme.fluent && width >= 1120
            readonly property var pages: Search.pages.filter(p => Theme.fluent || (p.key !== "system" && p.key !== "gaming"))
            readonly property var order: ["home", "system", "bluetooth", "network", "personalization", "apps", "accounts", "time", "gaming", "access", "privacy", "update"]
            readonly property var shown: {
                if (query === "")
                    return Theme.fluent ? order.map(k => pages.find(p => p.key === k)).filter(p => p) : pages;
                const options = desktop ? Search.options.filter(o => !["personalization/Taskbar", "personalization/Start", "personalization/Start › Folders"].includes(o.path)).concat([
                    {name: Theme.gnome || Theme.hypr ? "Top Bar" : "Plasma Panel", path: "personalization/Taskbar", icon: "window", words: "clock date taskbar position"},
                    {name: Theme.hypr ? "Search modes" : Theme.gnome ? "Dash" : "Application Launcher", path: "personalization/Start", icon: "apps", words: "favorites pin start kickoff"}
                ]) : Theme.legacy ? Search.options.filter(o => !["personalization/Taskbar", "personalization/Start › Folders"].includes(o.path)).concat([
                    {name: "Taskbar and clock", path: "personalization/Taskbar", icon: "window", words: "quick launch clock"},
                    {name: "Start menu", path: "personalization/Start", icon: "apps", words: "programs documents"}
                ]) : Search.options;
                return Layout.settingsMatches(query, pages, options);
            }

            function pick(item) {
                find.text = "";
                forceActiveFocus();
                visit(item.key);
            }
            readonly property var current: pages.find(p => p.key === page) ?? null
            readonly property var parentPage: Theme.fluent && current?.group ? pages.find(p => p.key === current.group) ?? null : null

            function reveal(item, view) {
                const y = item.mapToItem(view.contentItem, 0, 0).y;
                if (view === navigation && y + item.height <= view.height)
                    view.contentY = 0;
                else if (y < view.contentY)
                    view.contentY = Math.max(0, y - 6);
                else if (y + item.height > view.contentY + view.height)
                    view.contentY = Math.max(0, Math.min(view.contentHeight - view.height, y + item.height + 6 - view.height));
            }

            Connections {
                target: window.Window.window
                function onActiveFocusItemChanged() {
                    if (!window || !body || !navigation || !(Theme.windowsFamily || window.desktop))
                        return;
                    const item = window.Window.window?.activeFocusItem;
                    for (let node = item; node; node = node.parent) {
                        if (node === column || node === sideColumn) {
                            window.reveal(item, node === column ? body : navigation);
                            break;
                        }
                    }
                }
            }

            function step(by) {
                const at = shown.findIndex(p => p.key === page || p.key === current?.group);
                const next = shown[Math.max(0, Math.min(shown.length - 1, at + by))];
                if (next)
                    visit(next.key);
            }

            anchors.centerIn: parent
            width: max ? parent.width : Math.min(parent.width, grip.preferredWidth)
            height: max ? parent.height : Math.min(parent.height, grip.preferredHeight)

            ResizeGrip {
                id: grip
                panelKey: "preferences"
                visible: !window.max
                initialWidth: Theme.classic ? 880 : Theme.luna ? 950 : 1240
                initialHeight: Theme.classic ? 600 : Theme.luna ? 652 : 760
            }

            focus: true
            border.width: Theme.legacy ? 0 : 1
            color: Theme.legacy ? "transparent" : Theme.fluent ? Theme.alpha(Theme.c.surface, Settings.transparency ? 0.97 : 1) : Theme.acrylic
            Keys.onPressed: event => {
                if (page === "themes" && (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)) {
                    const delta = (event.key === Qt.Key_PageDown ? 1 : -1) * body.height * 0.8;
                    body.contentY = Math.max(0, Math.min(body.contentHeight - body.height, body.contentY + delta));
                    event.accepted = true;
                    return;
                }
                if (frame.item) {
                    const alt = event.modifiers & Qt.AltModifier;
                    const ctrl = event.modifiers & Qt.ControlModifier;
                    if (ctrl && event.key === Qt.Key_F)
                        frame.item.focusSearch();
                    else if (alt && event.key === Qt.Key_Left)
                        Theme.classic ? frame.item.goBack() : frame.item.back();
                    else if (Theme.classic && ctrl && [Qt.Key_Tab, Qt.Key_Backtab].includes(event.key))
                        frame.item.stepTab(event.modifiers & Qt.ShiftModifier ? -1 : 1);
                    else if (Theme.luna && event.key === Qt.Key_F6)
                        frame.item.focusList();
                    else if (Theme.luna && alt && event.key === Qt.Key_Right)
                        frame.item.forward();
                    else
                        return;
                    event.accepted = true;
                    return;
                }
                if (!Theme.fluent)
                    return;
                if (event.key === Qt.Key_Left && (event.modifiers & Qt.AltModifier) && canGoBack) {
                    back();
                    event.accepted = true;
                } else if (event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)) {
                    find.forceActiveFocus();
                    find.selectAll();
                    event.accepted = true;
                }
            }
            Keys.onUpPressed: event => {
                if (Theme.luna && (event.modifiers & Qt.AltModifier))
                    frame.item.up();
                else
                    step(-1);
            }
            Keys.onDownPressed: step(1)

            Loader {
                id: frame
                anchors.fill: parent
                active: Theme.legacy || window.desktop
                focus: active
                sourceComponent: window.desktop ? desktopFrame : Theme.classic ? classicFrame : lunaFrame
            }

            Component { id: desktopFrame; DesktopSettings { host: window } }
            Component { id: classicFrame; Classic.ClassicSettings { host: window } }
            Component { id: lunaFrame; XP.LunaSettings { host: window } }

            Caption {
                id: titlebar
                visible: !Theme.legacy && !window.desktop

                icon: "settings"
                title: "Settings"
                navigation: Theme.fluent
                canGoBack: window.canGoBack
                onBack: window.back()
                onMinimized: Panels.minimize("preferences", { path: window.path, history: window.history, max: window.max })
                max: window.max
                onClosed: Panels.close()
                onToggled: window.max = !window.max
            }

            Rectangle {
                id: sidebar
                visible: !Theme.legacy && !window.desktop

                anchors.top: titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                width: Theme.fluent ? Math.max(210, Math.min(292, window.width * 0.26)) : 280
                radius: Theme.size.overlay
                color: Theme.fluent ? "transparent" : Theme.c.surfaceContainer

                Rectangle {
                    id: playing

                    visible: Media.player !== null && !Theme.fluent
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 14
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 28
                    height: 56
                    radius: Theme.size.radius
                    color: Theme.alpha(Theme.c.onSurface, 0.05)
                    border.width: 1
                    border.color: Theme.stroke

                    Icon {
                        id: note

                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        name: "music_note"
                        color: Theme.c.primary
                    }

                    Column {
                        anchors.left: note.right
                        anchors.right: playControls.left
                        anchors.leftMargin: 10
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            width: parent.width
                            text: Media.title
                            elide: Text.ElideRight
                            font.pixelSize: Theme.font.small + 1
                        }

                        Label {
                            width: parent.width
                            text: Media.artist
                            elide: Text.ElideRight
                            font.pixelSize: Theme.font.small - 1
                            color: Theme.c.onSurfaceVariant
                        }
                    }

                    Row {
                        id: playControls

                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter

                        Button {
                            icon: Media.live ? "pause" : "play_arrow"
                            onClicked: Media.player.togglePlaying()
                        }

                        Button {
                            icon: "skip_next"
                            onClicked: Media.player.next()
                        }
                    }
                }

                Flickable {
                    id: navigation
                    anchors.fill: parent
                    anchors.margins: 14
                    contentHeight: sideColumn.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true

                    Column {
                        id: sideColumn

                        width: parent.width
                        spacing: 2

                        Item {
                            width: parent.width
                            height: profile.height
                            visible: !window.wide

                            Row {
                                id: profile
                                spacing: 12
                                bottomPadding: 18
                                topPadding: 6
                                leftPadding: 4

                                Avatar {
                                    size: 44
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter

                                    Label {
                                        text: Quickshell.env("USER") ?? ""
                                        font.weight: Font.DemiBold
                                    }

                                    Label {
                                        text: "Local account"
                                        font.pixelSize: Theme.font.small
                                        color: Theme.c.onSurfaceVariant
                                    }
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                enabled: Theme.fluent
                                onClicked: window.visit("accounts")
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: 34
                            radius: Theme.size.control
                            color: Theme.fluent && Theme.mode === "light" ? Theme.alpha("#ffffff", 0.8) : Theme.alpha(Theme.c.onSurface, 0.05)
                            border.width: 1
                            border.color: Theme.stroke

                            Rectangle {
                                visible: Theme.fluent
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - 2
                                height: find.activeFocus ? 2 : 1
                                color: find.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
                            }

                            TextInput {
                                id: find

                                anchors.left: parent.left
                                anchors.right: lens.left
                                anchors.leftMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                clip: true
                                color: Theme.c.onSurface
                                font.family: Theme.font.sans
                                font.pixelSize: Theme.font.body
                                onTextChanged: window.query = text.trim()
                                onAccepted: {
                                    if (window.shown.length > 0)
                                        window.pick(window.shown[0]);
                                }
                                Keys.onEscapePressed: text === "" ? Panels.close() : text = ""

                                Label {
                                    visible: find.text === ""
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Find a setting"
                                    color: Theme.c.onSurfaceVariant
                                }
                            }

                            Icon {
                                id: lens

                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                name: "search"
                                size: 16
                                color: Theme.c.onSurfaceVariant
                            }
                        }

                        Item {
                            width: 1
                            height: 8
                        }

                        Label {
                            visible: !window.shown.length
                            width: parent.width
                            padding: 10
                            text: "No settings found"
                            color: Theme.c.onSurfaceVariant
                        }

                        Repeater {
                            model: window.shown

                            Rectangle {
                                id: item

                                required property var modelData
                                readonly property bool chosen: window.page === modelData.key || window.parentPage?.key === modelData.key

                                onChosenChanged: if (chosen && Theme.windowsFamily && !window.query)
                                    Qt.callLater(revealSelection)

                                function revealSelection() {
                                    if (chosen && navigation.height > 0 && !find.activeFocus)
                                        window.reveal(item, navigation);
                                }

                                width: parent.width
                                height: 36
                                radius: Theme.fluent ? Theme.size.control : 6
                                color: chosen ? Theme.alpha(Theme.c.onSurface, 0.09) : itemArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 3
                                    height: item.chosen ? 18 : 0
                                    radius: 2
                                    color: Theme.c.primary

                                    Behavior on height {
                                        NumberAnimation {
                                            duration: Theme.anim.fast
                                        }
                                    }
                                }

                                Row {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 14
                                    width: parent.width - 20

                                    Image {
                                        id: badge

                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 20
                                        height: 20
                                        sourceSize: Qt.size(40, 40)
                                        source: Theme.fluent && !Settings.contrast && !window.query ? WinArt.section(item.modelData.key) : ""
                                        visible: status === Image.Ready
                                    }

                                    Icon {
                                        visible: !badge.visible
                                        name: item.modelData.icon
                                        size: 20
                                        fill: item.chosen ? 1 : 0
                                        color: item.chosen ? Theme.c.primary : Theme.c.onSurface
                                    }

                                    Label {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 36
                                        text: item.modelData.name
                                        font.weight: item.chosen ? Font.DemiBold : Font.Normal
                                    }
                                }

                                MouseArea {
                                    id: itemArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: window.pick(item.modelData)
                                }
                            }
                        }
                    }
                }
            }

            Loader {
                id: aside

                active: window.wide
                sourceComponent: Aside {}
                visible: window.wide
                anchors.top: titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                width: visible ? 260 : 0
            }

            Item {
                id: modern
                visible: !Theme.legacy && !window.desktop
                anchors.top: titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.left: sidebar.right
                anchors.right: aside.left
                anchors.margins: 28
                anchors.topMargin: 8
                anchors.rightMargin: 20

                Flow {
                    id: heading

                    width: parent.width

                    spacing: 12

                    Label {
                        visible: window.parentPage !== null
                        text: window.parentPage?.name ?? ""
                        font.pixelSize: heading.width < 600 ? 22 : 28
                        font.weight: Font.DemiBold
                        color: Theme.c.onSurfaceVariant

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.visit(window.parentPage.key)
                        }
                    }

                    Icon {
                        visible: window.parentPage !== null
                        height: 36
                        name: "chevron_right"
                        size: 20
                    }

                    Label {
                        text: window.current?.name ?? ""
                        font.pixelSize: heading.width < 600 ? 22 : 28
                        font.weight: Font.DemiBold
                        color: window.sub ? Theme.c.onSurfaceVariant : Theme.c.onSurface

                        MouseArea {
                            anchors.fill: parent
                            enabled: window.sub !== ""
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.visit(window.page)
                        }
                    }

                    Icon {
                        visible: window.sub !== ""
                        height: 36
                        name: "chevron_right"
                        size: 20
                    }

                    Label {
                        visible: window.sub !== ""
                        text: window.sub
                        font.pixelSize: heading.width < 600 ? 22 : 28
                        font.weight: Font.DemiBold
                    }
                }


                Flickable {
                    id: body

                    parent: frame.item?.viewport ?? modern
                    anchors.top: parent === modern ? heading.bottom : parent.top
                    anchors.topMargin: parent === modern ? 20 : 0
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    contentHeight: column.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: column

                        width: parent.width
                        spacing: Theme.legacy ? 2 : Theme.fluent ? 3 : 6

                        component PageSlot: Loader {
                            width: parent.width
                            visible: active
                        }

                        PageSlot {
                            active: window.page === "system"
                            sourceComponent: System {
                                pages: window.pages
                                onGo: key => window.visit(key)
                            }
                        }

                        PageSlot {
                            active: window.page === "multitasking"
                            sourceComponent: Multitasking {}
                        }

                        PageSlot {
                            active: window.page === "clipboard"
                            sourceComponent: ClipboardPage {}
                        }

                        Network {
                            width: parent.width
                            visible: window.page === "network"
                            sub: window.sub
                            onOpened: name => window.visit(window.page + (name ? "/" + name : ""))
                        }

                        Loader {
                            width: parent.width
                            active: Theme.fluent && window.page === "home"
                            visible: active
                            sourceComponent: WindowsHome {
                                onGo: path => window.visit(path)
                            }
                        }

                        PageSlot {
                            active: ((!Theme.fluent && window.page === "home") || ["bluetooth", "sound"].includes(window.page)) && window.sub === ""
                            sourceComponent: Home {
                                page: window.page
                                onGo: key => window.visit(key)
                            }
                        }

                        Devices {
                            width: parent.width
                            visible: window.page === "bluetooth"
                            sub: window.sub
                            onOpened: name => window.visit(window.page + (name ? "/" + name : ""))
                        }

                        PageSlot {
                            active: window.page === "themes"
                            sourceComponent: DesignChoices {}
                        }

                        component DesignChoices: Column {
                            spacing: 10

                            Label {
                                text: "Design"
                                font.pixelSize: Theme.font.title
                                font.weight: Font.DemiBold
                            }

                            Label {
                                width: parent.width
                                text: "Changes the bar, start menu, panels, window corners and app controls together."
                                wrapMode: Text.Wrap
                                color: Theme.c.onSurfaceVariant
                            }

                            Flow {
                                width: parent.width
                                spacing: 12

                                Preview {
                                    title: "Windows 11"
                                    detail: "Taskbar, Start and quick settings"
                                    chosen: Theme.style === "windows"
                                    onPicked: Quickshell.execDetached(["igris", "style", "windows"])

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        width: parent.width
                                        height: 14
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)

                                        Row {
                                            anchors.centerIn: parent
                                            spacing: 4

                                            Repeater {
                                                model: 6

                                                Rectangle {
                                                    width: 8
                                                    height: 8
                                                    radius: 2
                                                    color: index === 0 ? Theme.c.primary : Theme.c.onSurfaceVariant
                                                }
                                            }
                                        }
                                    }

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 18
                                        width: 90
                                        height: 70
                                        radius: 4
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)
                                        border.width: 1
                                        border.color: Theme.alpha(Theme.c.outlineVariant, 0.8)
                                    }
                                }

                                Preview {
                                    title: "Windows 2000"
                                    detail: "Classic Start and cascading menus"
                                    chosen: Theme.classic
                                    onPicked: Quickshell.execDetached(["igris", "style", "2000"])

                                    Rectangle {
                                        anchors.fill: parent
                                        color: "#008080"

                                        Rectangle {
                                            anchors.bottom: parent.bottom
                                            width: parent.width
                                            height: 12
                                            color: "#d4d0c8"
                                        }

                                        Rectangle {
                                            anchors.bottom: parent.bottom
                                            anchors.bottomMargin: 12
                                            width: 64
                                            height: parent.height * 0.66
                                            color: "#d4d0c8"
                                            border.color: "white"

                                            Rectangle {
                                                x: 2
                                                y: 2
                                                width: 8
                                                height: parent.height - 4
                                                color: "#0a246a"
                                            }
                                        }
                                    }
                                }

                                Preview {
                                    title: "macOS"
                                    detail: "Menu bar, Dock and Launchpad"
                                    chosen: Theme.style === "macos"
                                    onPicked: Quickshell.execDetached(["igris", "style", "macos"])

                                    Rectangle {
                                        width: parent.width
                                        height: 9
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.7)

                                        Row {
                                            x: 5
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 5

                                            Repeater {
                                                model: 4

                                                Rectangle {
                                                    width: index === 0 ? 5 : 12
                                                    height: 4
                                                    radius: 2
                                                    color: Theme.c.onSurface
                                                    opacity: index === 0 ? 1 : 0.5
                                                }
                                            }
                                        }
                                    }

                                    Rectangle {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 5
                                        width: macDock.width + 10
                                        height: 17
                                        radius: 6
                                        color: Theme.alpha(Theme.c.surfaceContainerHigh, 0.7)
                                        border.width: 1
                                        border.color: Theme.alpha(Theme.c.onSurface, 0.15)

                                        Row {
                                            id: macDock

                                            anchors.centerIn: parent
                                            spacing: 3

                                            Repeater {
                                                model: 8

                                                Rectangle {
                                                    width: 10
                                                    height: 10
                                                    radius: 3
                                                    color: [Theme.c.primary, Theme.c.tertiary, Theme.c.secondary, Theme.c.error][index % 4]
                                                }
                                            }
                                        }
                                    }
                                }

                                Preview {
                                    title: "GNOME"
                                    detail: "Top bar, Activities and app grid"
                                    chosen: Theme.style === "gnome"
                                    onPicked: Quickshell.execDetached(["igris", "style", "gnome"])

                                    Rectangle {
                                        width: parent.width
                                        height: 11
                                        color: "#000000"

                                        Rectangle {
                                            x: 5
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 18
                                            height: 5
                                            radius: 3
                                            color: "#ffffff"
                                            opacity: 0.8
                                        }

                                        Rectangle {
                                            anchors.centerIn: parent
                                            width: 26
                                            height: 4
                                            radius: 2
                                            color: "#ffffff"
                                        }

                                        Rectangle {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 5
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 20
                                            height: 6
                                            radius: 3
                                            color: "#ffffff"
                                            opacity: 0.6
                                        }
                                    }

                                    Rectangle {
                                        anchors.centerIn: parent
                                        anchors.verticalCenterOffset: 6
                                        width: 110
                                        height: 74
                                        radius: 10
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)
                                    }
                                }

                                Preview {
                                    title: "KDE"
                                    detail: "Panel, Kickoff and task list"
                                    chosen: Theme.style === "kde"
                                    onPicked: Quickshell.execDetached(["igris", "style", "kde"])

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        width: parent.width
                                        height: 15
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.97)

                                        Row {
                                            x: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 4

                                            Rectangle {
                                                width: 9
                                                height: 9
                                                radius: 2
                                                color: Theme.c.primary
                                            }

                                            Repeater {
                                                model: 3

                                                Rectangle {
                                                    width: 34
                                                    height: 9
                                                    radius: 2
                                                    color: Theme.alpha(Theme.c.onSurface, index === 0 ? 0.25 : 0.12)
                                                }
                                            }
                                        }

                                        Rectangle {
                                            anchors.right: parent.right
                                            anchors.rightMargin: 4
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 26
                                            height: 6
                                            radius: 2
                                            color: Theme.alpha(Theme.c.onSurface, 0.3)
                                        }
                                    }

                                    Rectangle {
                                        x: 6
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 18
                                        width: 92
                                        height: 86
                                        radius: 3
                                        color: Theme.alpha(Theme.c.surfaceContainer, 0.95)
                                        border.width: 1
                                        border.color: Theme.alpha(Theme.c.outlineVariant, 0.8)

                                        Rectangle {
                                            width: 26
                                            height: parent.height
                                            radius: 3
                                            color: Theme.alpha(Theme.c.onSurface, 0.06)
                                        }
                                    }
                                }

                                Preview {
                                    title: "Windows XP"
                                    detail: "Luna taskbar, green Start and classic groups"
                                    chosen: Theme.style === "xp"
                                    onPicked: Quickshell.execDetached(["igris", "style", "xp"])

                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        width: parent.width
                                        height: 14
                                        color: "#245edb"

                                        Rectangle {
                                            anchors.left: parent.left
                                            width: 28
                                            height: parent.height
                                            topRightRadius: 6
                                            bottomRightRadius: 6
                                            color: "#3c9e3d"
                                        }

                                        Row {
                                            x: 34
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 3

                                            Repeater {
                                                model: 2

                                                Rectangle {
                                                    width: 34
                                                    height: 9
                                                    radius: 2
                                                    color: index === 0 ? "#1a4ab0" : "#3d81f3"
                                                }
                                            }
                                        }

                                        Rectangle {
                                            anchors.right: parent.right
                                            width: 30
                                            height: parent.height
                                            color: "#128ce6"
                                        }
                                    }

                                    Rectangle {
                                        x: 4
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 15
                                        width: 88
                                        height: 84
                                        topLeftRadius: 5
                                        topRightRadius: 5
                                        color: "#1f5bd4"
                                        border.width: 1
                                        border.color: "#164fb5"

                                        Rectangle {
                                            x: 2
                                            y: 14
                                            width: 44
                                            height: 58
                                            color: "#ffffff"
                                        }

                                        Rectangle {
                                            x: 46
                                            y: 14
                                            width: 40
                                            height: 58
                                            color: "#d3e5fa"
                                        }

                                        Rectangle {
                                            x: 2
                                            y: 13
                                            width: 84
                                            height: 2
                                            color: "#e58931"
                                        }
                                    }
                                }
                                WorkspacePreviews {}
                            }

                            Entry {
                                visible: Theme.layout === "taskbar" || Theme.layout === "panel"
                                width: parent.width
                                card: true
                                icon: "vertical_align_bottom"
                                title: "Panel at the bottom"
                                detail: "Off puts it at the top"
                                interactive: false

                                Switch {
                                    checked: Theme.plasma ? Settings.kdeBottom : Settings.barBottom
                                    onToggled: value => {
                                        if (Theme.plasma)
                                            Settings.kdeBottom = value;
                                        else
                                            Settings.barBottom = value;
                                    }
                                }
                            }

                            Entry {
                                visible: Theme.layout === "taskbar"
                                width: parent.width
                                card: true
                                icon: "monitor_heart"
                                title: "System meters on the taskbar"
                                detail: "CPU, memory and temperature next to the widgets button"
                                interactive: false

                                Switch {
                                    checked: Settings.meters
                                    onToggled: value => Settings.meters = value
                                }
                            }

                            Label {
                                text: "Colors"
                                font.pixelSize: Theme.font.title
                                font.weight: Font.DemiBold
                                topPadding: 8
                            }

                            Flow {
                                width: parent.width
                                spacing: 12

                                Repeater {
                                    model: [
                                        {
                                            key: "dark",
                                            title: "Dark",
                                            detail: "Easy on the eyes at night",
                                            back: "#16181d",
                                            front: "#262a33",
                                            ink: "#e6e8ee"
                                        },
                                        {
                                            key: "light",
                                            title: "Light",
                                            detail: "Bright and clean",
                                            back: "#eef0f4",
                                            front: "#ffffff",
                                            ink: "#1b1d22"
                                        }
                                    ]

                                    Preview {
                                        id: modeCard

                                        required property var modelData

                                        title: modelData.title
                                        detail: modelData.detail
                                        chosen: Theme.mode === modelData.key
                                        onPicked: Quickshell.execDetached(["igris", "mode", modelData.key])

                                        Rectangle {
                                            anchors.fill: parent
                                            color: modeCard.modelData.back

                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: 140
                                                height: 80
                                                radius: 8
                                                color: modeCard.modelData.front

                                                Column {
                                                    x: 12
                                                    y: 14
                                                    spacing: 7

                                                    Rectangle {
                                                        width: 80
                                                        height: 7
                                                        radius: 3
                                                        color: modeCard.modelData.ink
                                                    }

                                                    Rectangle {
                                                        width: 110
                                                        height: 5
                                                        radius: 2
                                                        color: modeCard.modelData.ink
                                                        opacity: 0.4
                                                    }

                                                    Rectangle {
                                                        width: 40
                                                        height: 14
                                                        radius: 7
                                                        color: Theme.c.primary
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        PageSlot {
                            active: window.desktop && window.page === "personalization" && ["Taskbar", "Start", "Start › Folders"].includes(window.sub)
                            sourceComponent: DesktopPanel {
                                launcher: window.sub !== "Taskbar"
                            }
                        }

                        PageSlot {
                            active: Theme.legacy && window.page === "personalization" && ["Taskbar", "Start", "Start › Folders"].includes(window.sub)
                            sourceComponent: LegacyMenu {
                                start: window.sub !== "Taskbar"
                            }
                        }

                        PageSlot {
                            active: Theme.fluent && window.page === "personalization" && window.sub === "Taskbar"
                            sourceComponent: TaskbarPage {}
                        }

                        PageSlot {
                            active: window.page === "personalization" && window.sub === "Colors"
                            sourceComponent: ColorsPage {}
                        }

                        PageSlot {
                            active: window.page === "personalization" && window.sub === "Lock screen"
                            sourceComponent: LockPage {}
                        }

                        PageSlot {
                            active: window.page === "personalization" && window.sub === "Fonts"
                            sourceComponent: FontsPage {}
                        }

                        PageSlot {
                            active: Theme.fluent && window.page === "personalization" && (window.sub === "Start" || window.sub === "Start › Folders")
                            sourceComponent: StartPage {
                                folders: window.sub === "Start › Folders"
                                onRequested: window.visit("personalization/Start › Folders")
                            }
                        }

                        PageSlot {
                            active: window.page === "personalization" && window.sub === ""
                            sourceComponent: AppearanceChoices {}
                        }

                        component AppearanceChoices: Column {
                            spacing: Theme.fluent ? 3 : 6

                            Entry {
                                visible: Theme.fluent
                                width: parent.width
                                card: true
                                icon: "wallpaper"
                                title: "Background"
                                detail: "Background image, slideshow"
                                onClicked: Panels.toggle("walls")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                visible: Theme.fluent
                                width: parent.width
                                card: true
                                icon: "palette"
                                title: "Colors"
                                detail: "Accent color, transparency effects, color theme"
                                onClicked: window.visit("personalization/Colors")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                visible: Theme.fluent
                                width: parent.width
                                card: true
                                icon: "style"
                                title: "Themes"
                                detail: "Design, dark and light mode, colors"
                                onClicked: window.visit("themes")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "lock"
                                title: "Lock screen"
                                detail: "Lock screen status, media controls, timeout"
                                onClicked: window.visit("personalization/Lock screen")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "apps"
                                title: Theme.hypr ? "Search modes" : Theme.gnome ? "Dash" : Theme.plasma ? "Application Launcher" : "Start"
                                detail: Theme.hypr ? "Apps, actions, commands, web and emoji" : window.desktop ? "Favorite applications and their order" : Theme.legacy ? "Programs and recent documents" : "Layout, recommendations, folders"
                                onClicked: window.visit("personalization/Start")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "window"
                                title: Theme.gnome || Theme.hypr ? "Top Bar" : Theme.plasma ? "Plasma Panel" : "Taskbar"
                                detail: window.desktop ? "Clock and notification settings" : Theme.legacy ? "Shortcuts and clock" : "Taskbar items, taskbar behaviors"
                                onClicked: window.visit("personalization/Taskbar")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "text_fields"
                                title: "Fonts"
                                detail: "Install, manage"
                                onClicked: window.visit("personalization/Fonts")

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                visible: Theme.fluent
                                width: parent.width
                                card: true
                                icon: "computer"
                                title: "Desktop icons"
                                detail: "This PC, Recycle Bin and the Desktop folder"
                                interactive: false

                                Switch {
                                    checked: Settings.desktopIcons
                                    onToggled: value => Settings.desktopIcons = value
                                }
                            }

                            Entry {
                                visible: !Theme.fluent
                                width: parent.width
                                card: true
                                icon: "dark_mode"
                                title: "Dark mode"
                                interactive: false

                                Switch {
                                    checked: Theme.mode === "dark"
                                    onToggled: value => Quickshell.execDetached(["igris", "mode", value ? "dark" : "light"])
                                }
                            }

                            Entry {
                                visible: !Theme.fluent
                                width: parent.width
                                card: true
                                icon: "palette"
                                title: "Accent"
                                detail: "Or follow the wallpaper"
                                interactive: false

                                Row {
                                    spacing: Theme.fluent ? 3 : 6

                                    Repeater {
                                        model: ["#e5484d", "#f76b15", "#ffc53d", "#46a758", "#12a594", "#0090ff", "#6e56cf", "#d6409f"]

                                        Rectangle {
                                            required property string modelData

                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 22
                                            height: 22
                                            radius: 11
                                            color: modelData
                                            border.width: swatch.containsMouse ? 2 : 0
                                            border.color: Theme.c.onSurface

                                            MouseArea {
                                                id: swatch

                                                anchors.fill: parent
                                                hoverEnabled: true
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: Quickshell.execDetached(["igris", "color", parent.modelData])
                                            }
                                        }
                                    }

                                    Button {
                                        visible: Theme.wallpaper !== ""
                                        anchors.verticalCenter: parent.verticalCenter
                                        icon: "image"
                                        onClicked: Quickshell.execDetached(["igris", "wall", Theme.wallpaper])
                                    }
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "animation"
                                title: "Animations"
                                detail: "Turning them off saves a little CPU"
                                interactive: false

                                Switch {
                                    checked: Settings.animations
                                    onToggled: value => Settings.animations = value
                                }
                            }

                            Entry {
                                visible: !Theme.fluent
                                width: parent.width
                                card: true
                                icon: "blur_on"
                                title: "Transparency effects"
                                detail: "Panels and menus show the desktop behind them"
                                interactive: false

                                Switch {
                                    checked: Settings.transparency
                                    onToggled: value => Settings.transparency = value
                                }
                            }

                            Entry {
                                visible: Settings.transparency
                                width: parent.width
                                card: true
                                icon: "opacity"
                                title: "Panel opacity"
                                detail: "Higher is more solid"
                                interactive: false

                                Stepper {
                                    value: Settings.opacity
                                    from: 50
                                    to: 100
                                    step: 2
                                    suffix: "%"
                                    onMoved: v => Settings.opacity = v
                                }
                            }

                            Folder {
                                width: parent.width
                                icon: "wallpaper"
                                title: "Wallpapers"
                                value: Settings.wallpaperDir
                                fallback: Settings.wallpapers
                                onSaved: text => Settings.wallpaperDir = text
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "autorenew"
                                title: "Change wallpaper every"
                                detail: "A random image from the folder"
                                interactive: false

                                Stepper {
                                    value: Settings.wallpaperMinutes
                                    from: 0
                                    to: 240
                                    step: 15
                                    suffix: " min"
                                    zero: "Never"
                                    onMoved: v => Settings.wallpaperMinutes = v
                                }
                            }
                        }
                        PageSlot {
                            active: window.page === "display"
                            sourceComponent: Screens {}
                        }

                        PageSlot {
                            active: window.page === "display"
                            sourceComponent: NightPage {}
                        }
                        Language {
                            width: parent.width
                            visible: window.page === "time"
                        }

                        PageSlot {
                            active: window.page === "time"
                            sourceComponent: ClockPage {}
                        }
                        PageSlot {
                            active: window.page === "power"
                            sourceComponent: PowerPage {}
                        }
                        PageSlot {
                            active: window.page === "notifications"
                            sourceComponent: AlertsPage {}
                        }
                        PageSlot {
                            active: window.page === "accounts"
                            sourceComponent: Accounts {}
                        }

                        PageSlot {
                            active: window.page === "access"
                            sourceComponent: Access {}
                        }

                        PageSlot {
                            active: window.page === "gaming"
                            sourceComponent: Gaming {}
                        }

                        Privacy {
                            width: parent.width
                            visible: window.page === "privacy"
                        }

                        Loader {
                            width: parent.width
                            active: window.page === "update"
                            visible: active
                            sourceComponent: Updates {}
                        }

                        PageSlot {
                            active: window.page === "apps"
                            sourceComponent: Apps {
                                sub: window.sub
                                onOpened: name => window.visit(window.page + (name ? "/" + name : ""))
                            }
                        }

                        PageSlot {
                            active: window.page === "apps" && window.sub === ""
                            sourceComponent: ResultLimit {}
                        }
                        PageSlot {
                            active: window.page === "weather"
                            sourceComponent: WeatherPage {}
                        }
                        Storage {
                            width: parent.width
                            visible: window.page === "storage"
                        }

                        PageSlot {
                            active: window.page === "about"
                            sourceComponent: AboutPage {}
                        }
                    }
                }
            }
        }
    }
}
