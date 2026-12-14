import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "taskview"
    dim: true

    content: FocusScope {
        id: view

        readonly property bool mac: Theme.style === "macos"
        readonly property var spaces: I3.workspaces.values.filter(w => w.monitor?.name === I3.focusedMonitor?.name).sort((a, b) => a.number - b.number)
        property string shown: I3.focusedWorkspace?.name ?? ""
        readonly property var windows: Windows.on(shown)
        readonly property int next: Math.max(0, ...I3.workspaces.values.map(w => w.number)) + 1

        function swap(from, to) {
            if (!from || !to || from.name === to.name)
                return;
            const a = from.name.replace(/"/g, "");
            const b = to.name.replace(/"/g, "");
            I3.dispatch(`rename workspace "${a}" to "igris-swap"; rename workspace "${b}" to "${a}"; rename workspace "igris-swap" to "${b}"`);
            const ka = String(from.number > 0 ? from.number : from.name);
            const kb = String(to.number > 0 ? to.number : to.name);
            Settings.desktopNames = Settings.desktopNames.map(n => {
                const [k, label] = n.split("\t");
                return k === ka ? kb + "\t" + label : k === kb ? ka + "\t" + label : n;
            });
        }

        focus: true
        Component.onCompleted: Windows.users++
        Component.onDestruction: Windows.users--

        Item {
            id: stage

            anchors.top: view.mac ? desks.bottom : parent.top
            anchors.bottom: view.mac ? parent.bottom : desks.top
            anchors.bottomMargin: view.mac ? 88 : 40
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 40

            readonly property int columns: Math.max(1, Math.min(4, Math.ceil(Math.sqrt(view.windows.length))))
            readonly property int rows: Math.max(1, Math.ceil(view.windows.length / columns))
            readonly property real cardWidth: Math.min(380, (width - (columns - 1) * 24) / columns)
            readonly property real cardHeight: Math.min(cardWidth * 0.66, (height - (rows - 1) * 24) / rows)

            Label {
                anchors.centerIn: parent
                visible: view.windows.length === 0
                text: view.mac ? "No windows in this space" : "No open windows on this desktop"
                font.pixelSize: Theme.font.title
                color: "white"

                Rectangle {
                    visible: !view.mac
                    z: -1
                    anchors.fill: parent
                    anchors.margins: -12
                    radius: Theme.size.control
                    color: "#99000000"
                }
            }

            Grid {
                anchors.centerIn: parent
                columns: stage.columns
                spacing: 24

                Repeater {
                    model: view.windows

                    Rectangle {
                        id: card

                        required property var modelData

                        width: stage.cardWidth
                        height: stage.cardHeight
                        radius: Theme.size.overlay
                        color: Theme.acrylic
                        border.width: area.containsMouse ? 2 : 1
                        border.color: area.containsMouse ? Theme.c.onSurface : Theme.stroke

                        Drag.active: area.drag.active
                        Drag.keys: ["window"]
                        Drag.hotSpot.x: width / 2
                        Drag.hotSpot.y: height / 2

                        Shade {
                            radius: parent.radius
                        }

                        Row {
                            x: 12
                            y: 10
                            width: parent.width - 52
                            spacing: 8

                            IconImage {
                                implicitSize: 18
                                asynchronous: true
                                source: WinArt.app(Windows.entry(card.modelData), card.modelData.app)
                            }

                            Label {
                                width: parent.width - 26
                                text: card.modelData.title || card.modelData.app
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            x: 10
                            y: 38
                            width: parent.width - 20
                            height: parent.height - 48
                            radius: Theme.size.control
                            color: Theme.alpha(Theme.c.onSurface, 0.05)

                            IconImage {
                                anchors.centerIn: parent
                                implicitSize: Math.min(96, parent.height * 0.5)
                                asynchronous: true
                                visible: !shot.ready
                                source: WinArt.app(Windows.entry(card.modelData), card.modelData.app)
                            }

                            Thumb {
                                id: shot

                                anchors.fill: parent
                                window: card.modelData.id
                            }
                        }

                        MouseArea {
                            id: area

                            property point home

                            anchors.fill: parent
                            hoverEnabled: true
                            drag.target: parent
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                            onPressed: home = Qt.point(card.x, card.y)
                            onReleased: {
                                if (card.Drag.target)
                                    card.Drag.drop();
                                card.x = home.x;
                                card.y = home.y;
                            }
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton) {
                                    Windows.close(card.modelData.id);
                                    return;
                                }
                                Panels.close();
                                Windows.focus(card.modelData.id);
                            }
                        }

                        Button {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 4
                            visible: area.containsMouse || hovered
                            icon: "close"
                            iconSize: 16
                            implicitWidth: 30
                            implicitHeight: 30
                            onClicked: Windows.close(card.modelData.id)
                        }
                    }
                }
            }
        }

        Panel {
            id: desks

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: view.mac ? parent.top : undefined
            anchors.bottom: view.mac ? undefined : parent.bottom
            width: Math.min(parent.width - 40, strip.implicitWidth + 24)
            height: 132

            Row {
                id: strip

                anchors.centerIn: parent
                spacing: 12

                Repeater {
                    model: view.spaces

                    Column {
                        id: desk

                        required property var modelData

                        spacing: 6

                        Rectangle {
                            id: tile

                            width: 168
                            height: 94
                            z: deskArea.drag.active ? 5 : 0
                            Drag.active: deskArea.drag.active
                            Drag.keys: ["desk"]
                            Drag.hotSpot.x: width / 2
                            Drag.hotSpot.y: height / 2
                            radius: Theme.size.radius
                            color: drop.containsDrag ? Theme.alpha(Theme.c.primary, 0.25) : Theme.alpha(Theme.c.onSurface, desk.modelData.name === view.shown ? 0.1 : 0.04)
                            border.width: desk.modelData.focused ? 2 : 1
                            border.color: desk.modelData.focused ? Theme.c.primary : Theme.stroke

                            Flow {
                                anchors.centerIn: parent
                                width: parent.width - 24
                                spacing: 6

                                Repeater {
                                    model: Windows.on(desk.modelData.name).slice(0, 8)

                                    IconImage {
                                        required property var modelData

                                        implicitSize: 24
                                        asynchronous: true
                                        source: WinArt.app(Windows.entry(modelData), modelData.app)
                                    }
                                }
                            }

                            MouseArea {
                                id: deskArea

                                property point home

                                anchors.fill: parent
                                hoverEnabled: true
                                drag.target: view.spaces.length > 1 ? parent : null
                                drag.threshold: 12
                                onEntered: view.shown = desk.modelData.name
                                onPressed: home = Qt.point(tile.x, tile.y)
                                onReleased: {
                                    if (tile.Drag.target)
                                        tile.Drag.drop();
                                    tile.x = home.x;
                                    tile.y = home.y;
                                }
                                onClicked: {
                                    Panels.close();
                                    desk.modelData.activate();
                                }
                            }

                            DropArea {
                                id: drop

                                anchors.fill: parent
                                keys: ["window", "desk"]
                                onDropped: drag => {
                                    if (drag.keys.includes("desk"))
                                        view.swap(drag.source.parent.modelData, desk.modelData);
                                    else
                                        Windows.send(drag.source.modelData.id, desk.modelData.name);
                                }
                            }
                        }

                        TextInput {
                            readonly property string key: String(desk.modelData.number > 0 ? desk.modelData.number : desk.modelData.name)
                            readonly property string saved: (Settings.desktopNames.find(n => n.split("\t")[0] === key) ?? "").split("\t")[1] ?? ""

                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 150
                            horizontalAlignment: TextInput.AlignHCenter
                            text: saved || "Desktop " + key
                            color: Theme.c.onSurface
                            selectByMouse: true
                            maximumLength: 32
                            font.family: Theme.font.sans
                            font.pixelSize: Theme.font.small + 1
                            onActiveFocusChanged: if (activeFocus)
                                selectAll()
                            onEditingFinished: {
                                const name = text.trim().replace(/\t/g, " ");
                                const rest = Settings.desktopNames.filter(n => n.split("\t")[0] !== key);
                                Settings.desktopNames = name && name !== "Desktop " + key ? rest.concat([key + "\t" + name]) : rest;
                                text = Qt.binding(() => saved || "Desktop " + key);
                            }
                            Keys.onEscapePressed: event => {
                                text = Qt.binding(() => saved || "Desktop " + key);
                                focus = false;
                            }
                        }
                    }
                }

                Column {
                    spacing: 6

                    Rectangle {
                        width: 120
                        height: 94
                        radius: Theme.size.radius
                        color: plus.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : Theme.alpha(Theme.c.onSurface, 0.04)
                        border.width: 1
                        border.color: Theme.stroke

                        Icon {
                            anchors.centerIn: parent
                            name: "add"
                            size: 28
                        }

                        MouseArea {
                            id: plus

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                Panels.close();
                                I3.dispatch(`workspace number ${view.next}`);
                            }
                        }
                    }

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: view.mac ? "New Space" : "New desktop"
                        font.pixelSize: Theme.font.small + 1
                    }
                }
            }
        }
    }
}
