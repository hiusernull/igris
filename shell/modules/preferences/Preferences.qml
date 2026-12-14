import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services
import qs.modules.macos as MacOS

Overlay {
    name: "preferences"
    dim: Theme.style !== "macos"

    content: FocusScope {
        focus: true

        Panel {
            id: window

            objectName: "host"
            property string page: mac ? "appearance" : Theme.fluent ? "home" : "themes"
            property string sub: ""

            property var history: []
            property int position: -1

            onPageChanged: {
                sub = "";
                if (mac && history[position] !== page) {
                    history = history.slice(0, position + 1).concat([page]);
                    position = history.length - 1;
                }
            }

            function travel(by) {
                if (history[position + by]) {
                    position += by;
                    page = history[position];
                }
            }

            function follow() {
                if (Panels.page === "")
                    return;
                const parts = Panels.page.split("/");
                page = parts[0];
                sub = parts[1] ?? "";
                Panels.page = "";
            }

            Component.onCompleted: {
                if (mac && !history.length) {
                    history = [page];
                    position = 0;
                }
                follow();
            }

            Connections {
                target: Panels

                function onPageChanged() {
                    window.follow();
                }
            }
            property string query: ""
            property bool max: false
            readonly property bool mac: Theme.style === "macos"
            readonly property bool wide: !mac && width >= 1120
            readonly property var pages: {
                const base = Search.pages.filter(p => Theme.fluent || (p.key !== "system" && p.key !== "gaming"));
                if (!mac)
                    return base;
                const names = { network: "Wi-Fi & Network", bluetooth: "Bluetooth", themes: "Desktop Profiles", display: "Displays", time: "Date & Time", multitasking: "Mission Control", accounts: "Users & Groups", privacy: "Privacy & Security", update: "Software Update" };
                const order = ["network", "bluetooth", "power", "home", "access", "appearance", "multitasking", "display", "personalization", "notifications", "sound", "time", "privacy", "accounts", "apps", "storage", "clipboard", "weather", "update", "themes", "about"];
                const extra = { key: "appearance", name: "Appearance", words: "dark light color wallpaper dock motion transparency", icon: "contrast" };
                return base.concat([extra]).map(p => Object.assign({}, p, { name: names[p.key] || p.name, words: p.name + " " + p.words })).sort((a, b) => order.indexOf(a.key) - order.indexOf(b.key));
            }
            readonly property var order: ["home", "system", "bluetooth", "network", "personalization", "apps", "accounts", "time", "gaming", "weather", "access", "privacy", "update"]
            readonly property var shown: query !== "" ? pages.filter(p => (p.name + " " + p.words).toLowerCase().includes(query.toLowerCase()) || Search.options.some(o => o.path.split("/")[0] === p.key && (o.name + " " + o.words).toLowerCase().includes(query.toLowerCase()))) : Theme.fluent ? order.map(k => pages.find(p => p.key === k)).filter(p => p) : pages
            readonly property var current: pages.find(p => p.key === page) ?? null
            readonly property var parentPage: Theme.fluent && current?.group ? pages.find(p => p.key === current.group) ?? null : null

            function step(by) {
                const at = shown.findIndex(p => p.key === page || p.key === current?.group);
                const next = shown[Math.max(0, Math.min(shown.length - 1, at + by))];
                if (next)
                    page = next.key;
            }

            anchors.centerIn: parent
            anchors.verticalCenterOffset: mac && !max ? -36 : 0
            width: max ? parent.width : Math.min(parent.width, mac ? 810 : 1240)
            height: max ? parent.height : Math.min(parent.height - (mac ? 106 : 0), mac ? 625 : 760)
            focus: true
            Keys.onUpPressed: step(-1)
            Keys.onDownPressed: step(1)

            Binding {
                target: window
                property: "color"
                when: window.mac
                value: Settings.contrast ? Theme.c.surface : Theme.mode === "dark" ? "#272729" : "#f4f4f6"
            }

            Shade {
                visible: window.mac
                depth: 22
                radius: window.radius
            }

            Caption {
                id: titlebar

                z: 2
                height: window.mac ? 47 : 40
                icon: window.mac ? "" : "settings"
                title: window.mac ? "" : "Settings"
                max: window.max
                onClosed: Panels.close()
                onToggled: window.max = !window.max
            }

            Rectangle {
                id: sidebar

                anchors.top: window.mac ? parent.top : titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.margins: window.mac ? 6 : 0
                width: window.mac ? 222 : 280
                radius: window.mac ? 17 : Theme.size.overlay
                color: window.mac ? Theme.alpha(Theme.c.onSurface, 0.055) : Theme.fluent ? "transparent" : Theme.c.surfaceContainer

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
                    anchors.fill: parent
                    anchors.margins: window.mac ? 9 : 14
                    anchors.topMargin: window.mac ? 41 : 14
                    contentHeight: sideColumn.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true

                    Column {
                        id: sideColumn

                        width: parent.width
                        spacing: 2

                        Row {
                            visible: !window.wide
                            spacing: 12
                            bottomPadding: window.mac ? 7 : 18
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

                        Rectangle {
                            width: parent.width
                            height: window.mac ? 29 : 34
                            radius: window.mac ? 15 : Theme.size.control
                            color: Theme.alpha(Theme.c.onSurface, 0.05)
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
                                onTextChanged: {
                                    window.query = text;
                                    const q = text.trim().toLowerCase();
                                    const option = q.length > 2 ? Search.options.find(o => o.name.toLowerCase().includes(q)) : null;
                                    if (option && !window.shown.some(p => p.name.toLowerCase().includes(q))) {
                                        const parts = option.path.split("/");
                                        window.page = parts[0];
                                        window.sub = parts[1] ?? "";
                                    } else if (window.shown.length > 0) {
                                        window.page = window.shown[0].key;
                                    }
                                }
                                Keys.onEscapePressed: text === "" ? Panels.close() : text = ""

                                Label {
                                    visible: find.text === ""
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: window.mac ? "Search" : "Find a setting"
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

                        Repeater {
                            model: window.shown

                            Rectangle {
                                id: item

                                required property var modelData
                                readonly property bool chosen: window.page === modelData.key || window.parentPage?.key === modelData.key

                                width: parent.width
                                height: window.mac ? 30 : 36
                                radius: window.mac ? 10 : Theme.fluent ? Theme.size.control : 6
                                color: chosen ? (window.mac ? "#087bf5" : Theme.alpha(Theme.c.onSurface, 0.09)) : itemArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                                Rectangle {
                                    anchors.left: parent.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 3
                                    height: !window.mac && item.chosen ? 18 : 0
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
                                    anchors.leftMargin: window.mac ? 7 : 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: window.mac ? 8 : 14

                                    Rectangle {
                                        visible: window.mac
                                        width: 21
                                        height: 21
                                        radius: 5.5
                                        color: ({
                                            network: "#0788fc", bluetooth: "#0788fc", power: "#33bd58",
                                            access: "#307de9", appearance: "#222327", multitasking: "#645ae6",
                                            display: "#497cea", personalization: "#9464eb", notifications: "#ff413c",
                                            sound: "#fc4260", privacy: "#248cfa", apps: "#239df5", weather: "#47adfe"
                                        })[item.modelData.key] ?? "#878991"
                                        Icon {
                                            anchors.centerIn: parent
                                            name: item.modelData.icon
                                            size: 15
                                            fill: 1
                                            color: "white"
                                        }
                                    }

                                    Icon {
                                        visible: !window.mac
                                        name: item.modelData.icon
                                        size: 20
                                        fill: item.chosen ? 1 : 0
                                        color: item.chosen ? (window.mac ? "white" : Theme.c.primary) : Theme.c.onSurface
                                    }

                                    Label {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: item.modelData.name
                                        width: window.mac ? item.width - 60 : implicitWidth
                                        color: window.mac && item.chosen ? "white" : Theme.c.onSurface
                                        font.weight: item.chosen ? Font.DemiBold : Font.Normal
                                    }
                                }

                                MouseArea {
                                    id: itemArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: window.page = item.modelData.key
                                }
                            }
                        }
                    }
                }
            }

            Aside {
                id: aside

                visible: window.wide
                anchors.top: titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.right: parent.right
                width: visible ? 260 : 0
            }

            Item {
                anchors.top: titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.left: sidebar.right
                anchors.right: aside.left
                anchors.margins: window.mac ? 21 : 28
                anchors.topMargin: window.mac ? -37 : 8
                anchors.rightMargin: 20

                Row {
                    id: heading

                    spacing: window.mac ? 8 : 12

                    Row {
                        visible: window.mac
                        anchors.verticalCenter: parent.verticalCenter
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
                    }

                    Label {
                        visible: window.parentPage !== null
                        text: window.parentPage?.name ?? ""
                        font.pixelSize: window.mac ? 16 : 28
                        anchors.verticalCenter: window.mac ? parent.verticalCenter : undefined
                        font.weight: Font.DemiBold
                        color: Theme.c.onSurfaceVariant

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.page = window.parentPage.key
                        }
                    }

                    Icon {
                        visible: window.parentPage !== null
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevron_right"
                        size: 20
                    }

                    Label {
                        text: window.current?.name ?? ""
                        font.pixelSize: window.mac ? 16 : 28
                        anchors.verticalCenter: window.mac ? parent.verticalCenter : undefined
                        font.weight: Font.DemiBold
                        color: window.sub ? Theme.c.onSurfaceVariant : Theme.c.onSurface

                        MouseArea {
                            anchors.fill: parent
                            enabled: window.sub !== ""
                            cursorShape: Qt.PointingHandCursor
                            onClicked: window.sub = ""
                        }
                    }

                    Icon {
                        visible: window.sub !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevron_right"
                        size: 20
                    }

                    Label {
                        visible: window.sub !== ""
                        text: window.sub
                        font.pixelSize: window.mac ? 16 : 28
                        anchors.verticalCenter: window.mac ? parent.verticalCenter : undefined
                        font.weight: Font.DemiBold
                    }
                }


                Flickable {
                    anchors.top: heading.bottom
                    anchors.topMargin: window.mac ? 13 : 20
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    contentHeight: column.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: column

                        width: parent.width
                        spacing: 6

                        Loader {
                            width: parent.width
                            active: window.mac && window.page === "appearance"
                            visible: active
                            sourceComponent: MacOS.Appearance {
                                onNavigate: page => window.page = page
                            }
                        }

                        System {
                            width: parent.width
                            visible: window.page === "system"
                            pages: window.pages
                            onGo: key => window.page = key
                        }

                        Multitasking {
                            width: parent.width
                            visible: window.page === "multitasking"
                        }

                        ClipboardPage {
                            width: parent.width
                            visible: window.page === "clipboard"
                        }

                        Network {
                            width: parent.width
                            visible: window.page === "network"
                            sub: window.sub
                            onOpened: name => window.sub = name
                        }

                        Home {
                            width: parent.width
                            visible: ["home", "bluetooth", "sound"].includes(window.page) && window.sub === ""
                            page: window.page
                            onGo: key => window.page = key
                        }

                        Devices {
                            width: parent.width
                            visible: window.page === "bluetooth"
                            sub: window.sub
                            onOpened: name => window.sub = name
                        }

                        Column {
                            width: parent.width
                            spacing: 10
                            visible: window.page === "themes"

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
                                    title: "Windows"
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
                                    checked: Settings.barBottom
                                    onToggled: value => Settings.barBottom = value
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

                        TaskbarPage {
                            width: parent.width
                            visible: window.page === "personalization" && window.sub === "Taskbar"
                        }

                        ColorsPage {
                            width: parent.width
                            visible: window.page === "personalization" && window.sub === "Colors"
                        }

                        LockPage {
                            width: parent.width
                            visible: window.page === "personalization" && window.sub === "Lock screen"
                        }

                        FontsPage {
                            width: parent.width
                            visible: window.page === "personalization" && window.sub === "Fonts"
                        }

                        StartPage {
                            width: parent.width
                            visible: window.page === "personalization" && (window.sub === "Start" || window.sub === "Start › Folders")
                            folders: window.sub === "Start › Folders"
                            onFoldersChanged: if (folders)
                                window.sub = "Start › Folders"
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "personalization" && window.sub === ""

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
                                onClicked: window.sub = "Colors"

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
                                onClicked: window.page = "themes"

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
                                onClicked: window.sub = "Lock screen"

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "apps"
                                title: "Start"
                                detail: "Layout, recommendations, folders"
                                onClicked: window.sub = "Start"

                                Icon {
                                    name: "chevron_right"
                                    size: 16
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "window"
                                title: "Taskbar"
                                detail: "Taskbar items, taskbar behaviors"
                                onClicked: window.sub = "Taskbar"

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
                                onClicked: window.sub = "Fonts"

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
                                    spacing: 6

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
                        Screens {
                            width: parent.width
                            visible: window.page === "display"
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "display"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "nightlight"
                                title: "Night light"
                                interactive: false

                                Switch {
                                    checked: Settings.night
                                    onToggled: value => Settings.night = value
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "schedule"
                                title: "Only at night"
                                detail: "Warm from 19:30 to 07:00, fading over 30 minutes"
                                interactive: false

                                Switch {
                                    checked: Settings.nightScheduled
                                    onToggled: value => Settings.nightScheduled = value
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "thermostat"
                                title: "Night temperature"
                                interactive: false

                                Stepper {
                                    value: Settings.nightTemperature
                                    from: 2500
                                    to: 6000
                                    step: 250
                                    suffix: " K"
                                    onMoved: v => Settings.nightTemperature = v
                                }
                            }
                        }
                        Language {
                            width: parent.width
                            visible: window.page === "time"
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "time"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "schedule"
                                title: "24-hour clock"
                                interactive: false

                                Switch {
                                    checked: Settings.clock24
                                    onToggled: value => Settings.clock24 = value
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "calendar_today"
                                title: "Date in bar"
                                interactive: false

                                Switch {
                                    checked: Settings.showDate
                                    onToggled: value => Settings.showDate = value
                                }
                            }

                            Label {
                                topPadding: 14
                                bottomPadding: 4
                                text: "Regional format"
                                font.weight: Font.DemiBold
                            }

                            Entry {
                                id: shortDate

                                readonly property var formats: ["dd.MM.yyyy", "MM/dd/yyyy", "dd/MM/yyyy", "yyyy-MM-dd", "d MMM yyyy"]

                                width: parent.width
                                card: true
                                icon: "calendar_today"
                                title: "Short date"
                                detail: Qt.formatDate(new Date(), Settings.dateFormat)
                                interactive: false

                                Choice {
                                    options: shortDate.formats.map(f => Qt.formatDate(new Date(), f))
                                    current: shortDate.formats.indexOf(Settings.dateFormat)
                                    onPicked: index => Settings.dateFormat = shortDate.formats[index]
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "calendar_today"
                                title: "First day of week"
                                interactive: false

                                Choice {
                                    options: ["Sunday", "Monday", "Saturday"]
                                    current: [0, 1, 6].indexOf(Settings.weekStart)
                                    onPicked: index => Settings.weekStart = [0, 1, 6][index]
                                }
                            }
                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "power"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "lock_clock"
                                title: "Lock after"
                                interactive: false

                                Stepper {
                                    value: Settings.lockMinutes
                                    from: 0
                                    to: 120
                                    suffix: " min"
                                    zero: "Never"
                                    onMoved: v => Settings.lockMinutes = v
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "desktop_access_disabled"
                                title: "Screen off after"
                                interactive: false

                                Stepper {
                                    value: Settings.screenOffMinutes
                                    from: 0
                                    to: 120
                                    suffix: " min"
                                    zero: "Never"
                                    onMoved: v => Settings.screenOffMinutes = v
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "bedtime"
                                title: "Suspend after"
                                detail: "Only on battery"
                                interactive: false

                                Stepper {
                                    value: Settings.suspendMinutes
                                    from: 0
                                    to: 120
                                    suffix: " min"
                                    zero: "Never"
                                    onMoved: v => Settings.suspendMinutes = v
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "lock_clock"
                                title: "Lock before sleep"
                                detail: "Lid, suspend key or systemctl"
                                interactive: false

                                Switch {
                                    checked: Settings.lockOnSleep
                                    onToggled: value => Settings.lockOnSleep = value
                                }
                            }
                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "notifications"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "do_not_disturb_on"
                                title: "Do not disturb"
                                detail: "Critical notifications still show"
                                interactive: false

                                Switch {
                                    checked: Settings.dnd
                                    onToggled: value => Settings.dnd = value
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "volume_up"
                                title: "Allow notifications to play sounds"
                                interactive: false

                                Switch {
                                    checked: Settings.sounds
                                    onToggled: value => Settings.sounds = value
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "timer"
                                title: "Popup time"
                                interactive: false

                                Stepper {
                                    value: Settings.notificationSeconds
                                    from: 1
                                    to: 30
                                    suffix: " s"
                                    onMoved: v => Settings.notificationSeconds = v
                                }
                            }

                            Label {
                                visible: Settings.senders.length > 0
                                topPadding: 8
                                bottomPadding: 4
                                text: "Notifications from apps and other senders"
                                font.weight: Font.DemiBold
                            }

                            Repeater {
                                model: Settings.senders.slice().sort((a, b) => a.localeCompare(b))

                                Entry {
                                    id: sender

                                    required property string modelData

                                    width: parent.width
                                    card: true
                                    icon: "notifications"
                                    title: modelData
                                    detail: Settings.muted.includes(modelData) ? "Off" : "On: banners, sounds"
                                    interactive: false

                                    Switch {
                                        checked: !Settings.muted.includes(sender.modelData)
                                        onToggled: value => Settings.muted = value ? Settings.muted.filter(a => a !== sender.modelData) : Settings.muted.concat([sender.modelData])
                                    }
                                }
                            }
                        }
                        Accounts {
                            width: parent.width
                            visible: window.page === "accounts"
                        }

                        Access {
                            width: parent.width
                            visible: window.page === "access"
                        }

                        Gaming {
                            width: parent.width
                            visible: window.page === "gaming"
                        }

                        Privacy {
                            width: parent.width
                            visible: window.page === "privacy"
                        }

                        Updates {
                            width: parent.width
                            visible: window.page === "update"
                        }

                        Apps {
                            width: parent.width
                            visible: window.page === "apps"
                            sub: window.sub
                            onOpened: name => window.sub = name
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "apps" && window.sub === ""

                            Entry {
                                width: parent.width
                                card: true
                                icon: "format_list_numbered"
                                title: "Results"
                                interactive: false

                                Stepper {
                                    value: Settings.launcherResults
                                    from: 3
                                    to: 15
                                    onMoved: v => Settings.launcherResults = v
                                }
                            }

                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "weather"

                            Entry {
                                width: parent.width
                                card: true
                                icon: "partly_cloudy_day"
                                title: "Weather in the dashboard"
                                detail: "From wttr.in, at most every 30 minutes"
                                interactive: false

                                Switch {
                                    checked: Settings.weather
                                    onToggled: value => Settings.weather = value
                                }
                            }

                            Folder {
                                width: parent.width
                                visible: Settings.weather
                                icon: "location_on"
                                title: "Location"
                                value: Settings.weatherLocation
                                fallback: "Detected from your connection"
                                onSaved: text => Settings.weatherLocation = text
                            }
                        }
                        Column {
                            width: parent.width
                            spacing: 6
                            visible: window.page === "storage"

                            StoragePage {
                                width: parent.width
                            }

                            Label {
                                topPadding: 14
                                bottomPadding: 4
                                text: "Save locations"
                                font.weight: Font.DemiBold
                            }

                            Folder {
                                width: parent.width
                                icon: "screenshot_monitor"
                                title: "Screenshots"
                                value: Settings.screenshotDir
                                fallback: Settings.screenshots
                                onSaved: text => Settings.screenshotDir = text
                            }
                        }

                        Column {
                            width: parent.width
                            spacing: 6
                            id: aboutPage

                            visible: window.page === "about"

                            property var specs: ({})
                            readonly property var device: [["Device name", specs.name], ["Device model", specs.model], ["Processor", specs.processor ? specs.processor + " (" + specs.threads + " threads)" : ""], ["Installed RAM", specs.memory ? (specs.memory / 1073741824).toFixed(1) + " GB" : ""], ["System type", specs.type]]
                            readonly property var system: [["Edition", specs.os], ["Kernel", specs.kernel], ["Installed on", specs.installed], ["Compositor", specs.sway], ["Shell", "igris on Quickshell"]]

                            onVisibleChanged: if (visible && !specs.name)
                                specRead.running = true

                            Process {
                                id: specRead

                                command: ["igris", "about"]
                                stdout: StdioCollector {
                                    onStreamFinished: {
                                        try {
                                            aboutPage.specs = JSON.parse(text);
                                        } catch (e) {}
                                    }
                                }
                            }

                            Repeater {
                                model: [["Device specifications", "device"], ["System specifications", "system"]]

                                Rectangle {
                                    id: specBox

                                    required property var modelData
                                    readonly property var rows: aboutPage[modelData[1]]

                                    width: parent.width
                                    height: specColumn.y + specColumn.implicitHeight + 16
                                    radius: Theme.size.radius
                                    color: Theme.alpha(Theme.c.onSurface, 0.04)
                                    border.width: 1
                                    border.color: Theme.stroke

                                    Label {
                                        x: 16
                                        y: 14
                                        text: specBox.modelData[0]
                                        font.weight: Font.DemiBold
                                    }

                                    Button {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 12
                                        y: 8
                                        text: "Copy"
                                        onClicked: Quickshell.clipboardText = specBox.modelData[0] + "\n" + specBox.rows.map(r => r[0] + "\t" + (r[1] ?? "")).join("\n")
                                    }

                                    Column {
                                        id: specColumn

                                        x: 16
                                        y: 48
                                        width: parent.width - 32
                                        spacing: 6

                                        Repeater {
                                            model: specBox.rows

                                            Row {
                                                required property var modelData

                                                spacing: 0

                                                Label {
                                                    width: 180
                                                    text: modelData[0]
                                                    color: Theme.c.onSurfaceVariant
                                                }

                                                Label {
                                                    width: specColumn.width - 180
                                                    text: modelData[1] ?? ""
                                                    elide: Text.ElideRight
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "cloud"
                                title: "igris"
                                detail: "A light sway desktop. Quickshell draws the shell, the igris tool themes everything."
                                interactive: false
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "description"
                                title: "Settings file"
                                detail: Settings.dir + "/settings.json"
                                interactive: false
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "keyboard"
                                title: "Keyboard shortcuts"
                                detail: "Every key binding, also with Super+F1"
                                onClicked: Panels.toggle("keys")

                                Icon {
                                    name: "chevron_right"
                                }
                            }

                            Entry {
                                width: parent.width
                                card: true
                                icon: "health_and_safety"
                                title: "Check the system"
                                detail: "Runs igris doctor in a terminal"
                                onClicked: Quickshell.execDetached(["igris", "term", "igris", "doctor"])

                                Icon {
                                    name: "chevron_right"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
