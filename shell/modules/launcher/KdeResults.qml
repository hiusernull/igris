import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

GridView {
    id: root

    property string query: ""
    property bool tiles: false
    property string emptyText: "No applications in this category"
    readonly property int columns: tiles ? Math.max(1, Math.floor(width / Math.max(98, Theme.font.body * 7))) : 1

    cellWidth: Math.floor(width / columns)
    cellHeight: tiles ? 67 + Theme.font.body * 2 : Math.max(50, (Theme.font.body + Theme.font.small) * 1.45 + 12)
    boundsBehavior: Flickable.StopAtBounds
    keyNavigationEnabled: false
    highlightMoveDuration: 0
    clip: true
    onModelChanged: {
        currentIndex = model?.length ? 0 : -1;
        positionViewAtBeginning();
    }

    function step(delta) {
        if (count)
            currentIndex = Math.max(0, Math.min(count - 1, currentIndex + delta));
    }

    function activate(index) {
        const entry = model[index];
        if (!entry)
            return;
        if (entry.place) {
            Panels.close();
            Places.open(entry.place);
        } else {
            Search.accept(query, entry);
        }
    }

    function togglePin(entry, task) {
        const app = entry?.id;
        if (!app || (task && entry.glyph))
            return;
        const pins = Array.from(task ? Settings.kdePins : Settings.kdeFavorites);
        const next = pins.includes(app) ? pins.filter(id => id !== app) : pins.concat([app]);
        if (task)
            Settings.kdePins = next;
        else
            Settings.kdeFavorites = next;
    }

    delegate: Rectangle {
        id: row

        required property var modelData
        required property int index
        readonly property bool chosen: GridView.isCurrentItem
        readonly property bool favorite: !!modelData.id && Settings.kdeFavorites.includes(modelData.id)
        readonly property bool pinned: !!modelData.id && Settings.kdePins.includes(modelData.id)

        width: root.cellWidth
        height: root.cellHeight
        color: chosen ? Theme.alpha(Theme.c.primary, 0.21) : "transparent"
        border.color: chosen ? Theme.alpha(Theme.c.primary, 0.75) : "transparent"
        radius: Theme.size.control

        Item {
            id: art

            width: root.tiles ? 42 : 32
            height: width
            x: root.tiles ? Math.round((parent.width - width) / 2) : 10
            y: root.tiles ? 9 : Math.round((parent.height - height) / 2)

            IconImage {
                anchors.fill: parent
                asynchronous: true
                visible: !row.modelData.glyph && !row.modelData.emoji
                source: visible ? Quickshell.iconPath(row.modelData.icon || "", "application-x-executable") : ""
            }

            Text {
                anchors.centerIn: parent
                visible: !!text
                text: row.modelData.emoji || row.modelData.glyph || ""
                font.family: row.modelData.emoji ? "Noto Color Emoji" : Theme.font.icon
                font.pixelSize: art.width - 3
                color: Theme.c.primary
            }
        }

        Column {
            x: root.tiles ? 4 : 52
            y: root.tiles ? 55 : Math.round((parent.height - height) / 2)
            width: parent.width - x - (root.tiles ? 4 : tools.width + 12)

            Label {
                width: parent.width
                textFormat: Text.PlainText
                text: row.modelData.name
                maximumLineCount: root.tiles ? 2 : 1
                wrapMode: root.tiles ? Text.Wrap : Text.NoWrap
                horizontalAlignment: root.tiles ? Text.AlignHCenter : Text.AlignLeft
            }

            Label {
                visible: !root.tiles && !!text
                width: parent.width
                textFormat: Text.PlainText
                text: row.modelData.genericName || row.modelData.comment || ""
                color: Theme.c.onSurfaceVariant
                font.pixelSize: Theme.font.small
            }
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPositionChanged: root.currentIndex = row.index
            onClicked: event => {
                if (event.button === Qt.RightButton)
                    root.togglePin(row.modelData, false);
                else
                    root.activate(row.index);
            }
        }

        Row {
            id: tools

            visible: !root.tiles && !!row.modelData.id
            anchors.right: parent.right
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Pin {
                visible: !row.modelData.glyph
                activePin: row.pinned
                glyph: "push_pin"
                description: activePin ? "Unpin from Task Manager" : "Pin to Task Manager"
                onClicked: root.togglePin(row.modelData, true)
            }
            Pin {
                activePin: row.favorite
                glyph: "star"
                description: activePin ? "Remove from Favorites" : "Add to Favorites"
                onClicked: root.togglePin(row.modelData, false)
            }
        }

        Pin {
            width: 24
            visible: root.tiles && row.chosen && !!row.modelData.id
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 2
            activePin: row.favorite
            glyph: "star"
            description: "Remove from Favorites"
            onClicked: root.togglePin(row.modelData, false)
        }
    }

    component Pin: Rectangle {
        id: pin

        required property bool activePin
        required property string glyph
        required property string description
        signal clicked()

        width: 29
        height: width
        radius: Theme.size.control
        color: area.containsMouse ? Theme.alpha(Theme.c.primary, 0.18) : "transparent"
        Accessible.name: description
        Accessible.role: Accessible.Button
        Accessible.onPressAction: clicked()
        Icon {
            anchors.centerIn: parent
            name: pin.glyph
            size: 18
            fill: pin.activePin ? 1 : 0
            color: pin.activePin ? Theme.c.primary : Theme.c.onSurfaceVariant
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: pin.clicked()
        }
    }

    Label {
        visible: root.count === 0
        anchors.centerIn: parent
        width: parent.width - 20
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.emptyText
        color: Theme.c.onSurfaceVariant
    }
}
