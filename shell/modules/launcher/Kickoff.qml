import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    id: overlay

    name: "launcher"
    when: Theme.plasma

    content: FocusScope {
        focus: true

        Panel {
            id: menu

            readonly property var apps: Search.builtin.concat(Search.apps).sort((a, b) => a.name.localeCompare(b.name))
            readonly property var groups: [
                ["favorites", "Favorites", "star"],
                ["all", "All Applications", "apps"],
                ["recent", "Recent Applications", "history"],
                ["Development", "Development", "code"],
                ["Education", "Education", "school"],
                ["Game", "Games", "sports_esports"],
                ["Graphics", "Graphics", "palette"],
                ["Network", "Internet", "public"],
                ["AudioVideo", "Multimedia", "movie"],
                ["Office", "Office", "description"],
                ["Settings", "Settings", "tune"],
                ["System", "System", "memory"],
                ["Utility", "Utilities", "construction"]
            ].filter(group => ["favorites", "all", "recent", "Settings"].includes(group[0]) || apps.some(a => a.categories?.includes(group[0])))
            readonly property var places: ["personal", "documents", "downloads", "music", "pictures", "videos", "network"].map(key => {
                const place = Places.find(key);
                return { place: key, name: key === "personal" ? "Home" : place.name, comment: place.path, glyph: place.icon };
            })
            property bool files: false
            readonly property string group: groups[side.currentIndex]?.[0] ?? "favorites"
            readonly property bool browsing: !field.query && !files
            readonly property int split: Math.min(214, width * 0.34)
            readonly property var shown: {
                if (field.query)
                    return field.matches;
                if (files)
                    return places;
                if (group === "all")
                    return apps;
                if (group === "favorites" || group === "recent") {
                    const ids = group === "favorites" ? Settings.kdeFavorites : Launches.recent.map(item => item.id);
                    return ids.map(id => apps.find(app => app.id === id)).filter(app => app);
                }
                return apps.filter(app => app.categories?.includes(group) || (group === "Settings" && app.panel === "preferences"));
            }

            function reset() {
                files = false;
                side.currentIndex = 0;
                field.start(Panels.query);
                Panels.query = "";
                Panels.seeking = false;
            }

            function choose(index) {
                files = false;
                side.currentIndex = (index + groups.length) % groups.length;
                field.start("");
                results.currentIndex = results.count ? 0 : -1;
            }

            Component.onCompleted: reset()
            Connections {
                target: overlay
                function onOpenChanged() {
                    if (overlay.open)
                        menu.reset();
                }
            }

            anchors.left: parent.left
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Math.min(parent.width, 680)
            height: Math.min(parent.height, 540)
            radius: Theme.size.radius
            color: Theme.c.surfaceContainer

            Shade { radius: menu.radius }

            Avatar {
                x: 14
                anchors.verticalCenter: field.verticalCenter
                size: 36
            }

            Label {
                x: 60
                width: menu.split - x - 10
                anchors.verticalCenter: field.verticalCenter
                text: Quickshell.env("USER") || "User"
                font.weight: Font.DemiBold
                font.pixelSize: Theme.font.title
            }

            KdeSearch {
                id: field

                x: menu.split + 8
                y: 13
                width: menu.width - x - 49
                targetView: results
                onCategory: delta => menu.choose(side.currentIndex + delta)
            }

            Button {
                anchors.right: parent.right
                anchors.rightMargin: 9
                anchors.verticalCenter: field.verticalCenter
                radius: Theme.size.control
                icon: "settings"
                Accessible.name: "System Settings"
                onClicked: Panels.settings("home")
            }

            Rectangle {
                id: body

                anchors.top: field.bottom
                anchors.topMargin: 13
                anchors.bottom: foot.top
                x: 1
                width: menu.width - 2
                color: Theme.c.surfaceContainerLowest

                ListView {
                    id: side

                    visible: menu.browsing
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 6
                    x: 6
                    width: menu.split - 12
                    model: menu.groups
                    currentIndex: 0
                    highlightMoveDuration: 0
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true

                    delegate: Rectangle {
                        id: category

                        required property var modelData
                        required property int index
                        readonly property bool chosen: ListView.isCurrentItem

                        width: side.width
                        height: Math.max(34, Theme.font.body + 18)
                        radius: Theme.size.control
                        color: chosen ? Theme.alpha(Theme.c.primary, 0.20) : pointer.containsMouse ? Theme.alpha(Theme.c.primary, 0.10) : "transparent"
                        border.color: chosen ? Theme.alpha(Theme.c.primary, 0.75) : "transparent"

                        Icon {
                            x: 9
                            anchors.verticalCenter: parent.verticalCenter
                            name: category.modelData[2]
                            fill: category.chosen ? 1 : 0
                            color: category.chosen ? Theme.c.primary : Theme.c.onSurfaceVariant
                        }

                        Label {
                            x: 36
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - 6
                            text: category.modelData[1]
                        }

                        MouseArea {
                            id: pointer

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: menu.choose(category.index)
                            onPositionChanged: {
                                if (!category.chosen && !hover.running)
                                    hover.start();
                            }
                            onExited: hover.stop()
                            Timer {
                                id: hover
                                interval: 170
                                onTriggered: if (pointer.containsMouse) menu.choose(category.index)
                            }
                        }
                    }
                }

                Rectangle {
                    visible: side.visible
                    x: menu.split
                    width: 1
                    height: parent.height
                    color: Theme.c.outlineVariant
                }

                KdeResults {
                    id: results

                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 6
                    x: side.visible ? menu.split + 7 : 6
                    width: parent.width - x - 6
                    query: field.query
                    tiles: menu.browsing && menu.group === "favorites"
                    model: menu.shown
                    emptyText: field.query ? field.empty : tiles ? "Select the star beside an application to add it to Favorites." : menu.group === "recent" ? "No recently launched applications" : "No applications in this category"
                }

                Repeater {
                    model: [0, body.height - 1]
                    Rectangle {
                        required property real modelData
                        y: modelData
                        width: body.width
                        height: 1
                        color: Theme.c.outlineVariant
                    }
                }
            }

            Item {
                id: foot

                anchors.bottom: parent.bottom
                width: parent.width
                height: 48

                Row {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Button {
                        icon: "apps"
                        text: menu.width > 510 ? "Applications" : ""
                        Accessible.name: "Applications"
                        radius: Theme.size.control
                        outlined: !menu.files
                        onClicked: menu.choose(0)
                    }
                    Button {
                        icon: "folder"
                        text: menu.width > 510 ? "Places" : ""
                        Accessible.name: "Places"
                        radius: Theme.size.control
                        outlined: menu.files
                        onClicked: {
                            menu.files = true;
                            field.start("");
                        }
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3

                    Button {
                        icon: "terminal"
                        Accessible.name: "Open KRunner"
                        radius: Theme.size.control
                        onClicked: Panels.toggle("runner")
                    }
                    Button {
                        icon: "lock"
                        text: menu.width > 580 ? "Lock" : ""
                        Accessible.name: "Lock"
                        radius: Theme.size.control
                        onClicked: {
                            Panels.close();
                            Panels.locked = true;
                        }
                    }
                    Button {
                        text: "Leave…"
                        icon: "power_settings_new"
                        radius: Theme.size.control
                        onClicked: Panels.toggle("session")
                    }
                }
            }
        }
    }
}
