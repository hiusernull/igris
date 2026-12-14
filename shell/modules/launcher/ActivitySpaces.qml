import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Item {
    id: root

    required property var controller
    readonly property bool compact: controller.apps
    readonly property string active: I3.focusedWorkspace?.name ?? ""
    readonly property var spaces: I3.workspaces.values.filter(w => w.monitor?.name === I3.focusedMonitor?.name).sort((a, b) => a.number - b.number)
    readonly property int cardCount: spaces.length + (windows.length ? 1 : 0)
    readonly property int at: Math.max(0, spaces.findIndex(w => w.name === active))
    readonly property int next: Math.max(0, ...I3.workspaces.values.map(w => w.number)) + 1
    readonly property var windows: Windows.on(active)
    readonly property int cols: Math.max(1, Math.ceil(Math.sqrt(windows.length * 1.3)))
    readonly property int rows: Math.ceil(windows.length / cols)
    readonly property real gap: compact ? 14 : 26
    readonly property real cardHeight: compact ? height - 6 : height - 32
    readonly property real cardWidth: compact ? Math.min(Math.max(12, (width - 24) / Math.max(1, cardCount) - gap), cardHeight * 1.7) : width * 0.84
    property int selected: 0
    property int target: 0

    function choose() {
        if (windows[selected])
            Windows.focus(windows[selected].id);
        Panels.close();
    }

    function closeSelected() {
        if (windows[selected])
            Windows.close(windows[selected].id);
    }

    function move(dx, dy) {
        selected = Math.max(0, Math.min(windows.length - 1, selected + dx + dy * cols));
    }

    function change(by) {
        const index = at + by;
        if (spaces[index])
            spaces[index].activate();
        else if (index === spaces.length && windows.length)
            I3.dispatch("workspace number " + next);
    }

    function transfer(by) {
        if (!windows[selected] || at + by < 0 || at + by > spaces.length)
            return;
        const dest = spaces[at + by];
        Windows.send(windows[selected].id, dest ? JSON.stringify(dest.name) : "number " + next);
    }

    onActiveChanged: {
        selected = 0;
        if (!compact)
            Thumbs.refresh();
    }
    onWindowsChanged: selected = Math.min(selected, Math.max(0, windows.length - 1))
    onCompactChanged: if (!compact) Thumbs.refresh()
    Component.onCompleted: if (!compact) Thumbs.refresh()

    MouseArea {
        anchors.fill: parent
        onClicked: Panels.close()
        onWheel: event => root.change(event.angleDelta.y < 0 ? 1 : -1)
    }

    Repeater {
        model: root.cardCount

        Rectangle {
            id: card

            required property int index
            readonly property bool extra: index === root.spaces.length
            readonly property bool active: index === root.at && !extra
            readonly property bool available: !extra || root.windows.length > 0
            readonly property var local: active ? root.windows : extra ? [] : Windows.on(root.spaces[index]?.name ?? "")
            readonly property int offset: index - root.at
            visible: root.compact || Math.abs(offset) <= 1
            width: root.cardWidth
            height: root.cardHeight
            x: (root.width - width) / 2 + (root.compact ? index - (root.cardCount - 1) / 2 : offset) * (width + root.gap)
            y: 3
            radius: root.compact ? 10 : 24
            gradient: Gradient {
                GradientStop { position: 0; color: "#254478" }
                GradientStop { position: 0.6; color: "#6264a8" }
                GradientStop { position: 1; color: "#34254f" }
            }
            opacity: active || press.containsMouse || root.target === offset ? 1 : 0.67

            Item {
                anchors.fill: parent
                clip: true

                Image {
                    anchors.fill: parent
                    source: Theme.wallpaper ? "file://" + Theme.wallpaper : ""
                    sourceSize.width: root.compact ? 270 : 1440
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -card.radius
                    radius: card.radius * 2
                    border.width: card.radius
                    border.color: "#222226"
                    color: "transparent"
                }
            }

            Rectangle {
                anchors.fill: parent
                color: card.active ? "#13000000" : "#35000000"
                border.width: 3
                border.color: (card.active && root.compact) || (root.target && card.offset === root.target) ? "white" : "transparent"
                radius: parent.radius
            }

            MouseArea {
                id: press

                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (card.available)
                        root.change(card.offset);
                    if (root.compact)
                        root.controller.toggleApps();
                    else if (card.active)
                        Panels.close();
                }
            }

            Repeater {
                model: root.compact && card.visible ? card.local : []
                Rectangle {
                    required property var modelData
                    width: Math.min(card.width - 10, card.width * modelData.width / root.controller.width)
                    height: Math.min(card.height - 10, card.height * modelData.height / root.controller.height)
                    x: Math.min(card.width - width - 5, Math.max(5, card.width * modelData.x / root.controller.width))
                    y: Math.min(card.height - height - 5, Math.max(5, card.height * modelData.y / root.controller.height))
                    color: "#dedde4"
                    radius: 3
                    border.color: "#797982"
                }
            }

            Icon {
                visible: !card.active && (!root.compact || card.extra) && card.available
                anchors.verticalCenter: parent.verticalCenter
                x: root.compact ? (card.width - width) / 2 : card.offset < 0 ? card.width - root.width * 0.04 : root.width * 0.04 - width
                size: 24
                color: "white"
                name: card.extra ? "add" : card.offset < 0 ? "chevron_left" : "chevron_right"
            }

            Repeater {
                model: !root.compact && card.active ? root.windows : []

                Item {
                    id: tile

                    required property int index
                    required property var modelData
                    readonly property int count: Math.min(root.cols, root.windows.length - Math.floor(index / root.cols) * root.cols)
                    readonly property real cw: (card.width - 44) / root.cols
                    readonly property real ch: (card.height - 36) / Math.max(1, root.rows)
                    readonly property real ratio: Math.max(0.5, Math.min(3, modelData.width / Math.max(1, modelData.height)))
                    readonly property bool hot: hover.hovered || (root.controller.keyboard && !root.controller.inDash && root.selected === index)
                    width: Math.max(32, Math.min(cw - 28, (ch - 62) * ratio))
                    height: width / ratio
                    x: (card.width - cw * count) / 2 + index % root.cols * cw + (cw - width) / 2
                    y: Math.floor(index / root.cols) * ch + (ch - height) / 2
                    z: hot ? 2 : 0

                    HoverHandler { id: hover }

                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: -3
                        radius: 6
                        color: tile.hot ? "#aacbff" : "#333335"
                    }
                    Thumb {
                        id: preview
                        anchors.fill: parent
                        window: tile.modelData.id
                    }
                    IconImage {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: (parent.height - implicitSize) * (preview.ready ? 1 : 0.5) + (preview.ready ? implicitSize / 2 : 0)
                        implicitSize: Math.max(16, Math.min(preview.ready ? 44 : 72, tile.height / 2))
                        source: Quickshell.iconPath(Windows.entry(tile.modelData)?.icon || tile.modelData.app, "application-x-executable")
                    }

                    Text {
                        y: parent.height + (preview.ready ? 25 : 7)
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: tile.cw - 12
                        horizontalAlignment: Text.AlignHCenter
                        visible: tile.hot || !preview.ready
                        text: tile.modelData.title || tile.modelData.app
                        color: "white"
                        style: Text.Outline
                        styleColor: "#66000000"
                        textFormat: Text.PlainText
                        font.family: Theme.font.sans
                        font.pixelSize: Theme.font.body
                        elide: Text.ElideRight
                    }

                    MouseArea {
                        anchors.fill: parent
                        property bool moved: false
                        onPressed: {
                            moved = false;
                            root.selected = tile.index;
                        }
                        onPositionChanged: mouse => {
                            if (!pressed)
                                return;
                            const x = mapToItem(card, mouse.x, mouse.y).x;
                            root.target = x < 0 && root.at > 0 ? -1 : x > card.width ? 1 : 0;
                            if (root.target)
                                moved = true;
                        }
                        onCanceled: root.target = 0
                        onReleased: {
                            if (root.target)
                                root.transfer(root.target);
                            root.target = 0;
                        }
                        onClicked: if (!moved) root.choose()
                    }

                    Rectangle {
                        visible: tile.hot
                        x: parent.width - 18
                        y: -12
                        width: 32
                        height: 32
                        radius: 16
                        color: close.containsMouse ? "#636367" : "#3c3c40"
                        Icon {
                            anchors.centerIn: parent
                            name: "close"
                            size: 19
                            color: "white"
                        }
                        MouseArea {
                            id: close
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Windows.close(tile.modelData.id)
                        }
                    }
                }
            }
        }
    }

    Row {
        visible: !root.compact
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter

        Repeater {
            model: root.cardCount
            Item {
                required property int index
                width: index === root.at ? 36 : 22
                height: 23
                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width - 14
                    height: 8
                    radius: 4
                    color: parent.index === root.at ? "white" : "#96969a"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.change(parent.index - root.at)
                }
            }
        }
    }
}
