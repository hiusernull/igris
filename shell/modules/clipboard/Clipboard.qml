import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "clipboard"
    dim: !Theme.fluent && !Theme.mac

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var all: {
                const flat = t => t.replace(/\s+/g, " ").trim();
                const pins = Clips.pins.map((text, i) => ({ id: "pin" + i, pin: i, text, image: false }));
                const keys = pins.map(p => flat(p.text));
                return pins.concat(Clips.entries.filter(e => !keys.some(k => k.startsWith(flat(e.text)) && flat(e.text).length > 0)));
            }
            readonly property var shown: {
                const q = search.text.trim().toLowerCase();
                return q ? all.filter(e => e.text.toLowerCase().includes(q)) : all;
            }
            readonly property var current: shown[list.currentIndex] ?? null
            readonly property bool picture: (current?.image ?? false) && Clips.shown === current.id
            property bool armed: false

            onCurrentChanged: Clips.show(current)

            function drop(entry) {
                if (entry.pin !== undefined)
                    Clips.unpin(entry.pin);
                else
                    Clips.remove(entry);
            }

            function pick(entry) {
                if (!entry)
                    return;
                if (entry.pin !== undefined)
                    Clips.paste(entry.pin, Theme.fluent);
                else
                    Clips.copy(entry, Theme.fluent);
                Panels.close();
            }

            x: Theme.fluent ? parent.width - width - Theme.size.gap * 2 : (parent.width - width) / 2
            y: Theme.fluent ? (Theme.bottom ? parent.height - height - Theme.size.gap * 2 : Theme.size.gap * 2) : parent.height * 0.08
            width: Theme.mac ? Math.min(600, parent.width) : Theme.fluent ? 380 : 600
            height: Theme.fluent ? Math.min(parent.height * 0.8, 520) : Math.min(parent.height * 0.8, 120 + list.contentHeight + (picture ? 196 : 0))
            focus: true
            Component.onCompleted: Clips.refresh()

            Item {
                id: head

                visible: Theme.fluent
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                height: visible ? 76 : 0

                Row {
                    spacing: 4

                    Repeater {
                        model: [["mood", "."], ["content_paste", ""]]

                        Button {
                            required property var modelData

                            icon: modelData[0]
                            active: modelData[1] === ""
                            onClicked: modelData[1] !== "" ? Panels.search(modelData[1]) : undefined
                        }
                    }
                }

                Label {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 6
                    text: "Clipboard"
                    font.weight: Font.DemiBold
                }

                Button {
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    text: panel.armed ? "Clear all?" : "Clear all"
                    active: panel.armed
                    onClicked: wipe.clicked()
                }
            }

            Rectangle {
                id: bar

                anchors.top: head.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                anchors.topMargin: Theme.fluent ? 4 : Theme.size.pad
                height: Theme.fluent ? 36 : 48
                radius: Theme.fluent ? Theme.size.control : Theme.size.round
                color: Theme.mac ? Theme.macCard : Theme.fluent ? Theme.alpha(Theme.c.onSurface, 0.05) : Theme.c.surfaceContainerHigh
                border.width: Theme.fluent ? 1 : 0
                border.color: Theme.stroke

                Rectangle {
                    visible: Theme.fluent
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 2
                    height: search.activeFocus ? 2 : 1
                    color: search.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
                }

                Icon {
                    id: glyph

                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    name: "content_paste_search"
                    size: 20
                    color: Theme.c.onSurfaceVariant
                }

                TextInput {
                    id: search

                    anchors.left: glyph.right
                    anchors.right: wipe.left
                    anchors.leftMargin: 12
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    focus: true
                    color: Theme.c.onSurface
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.fluent ? Theme.font.body : Theme.font.title
                    clip: true
                    onTextChanged: list.currentIndex = 0
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onReturnPressed: panel.pick(panel.shown[list.currentIndex])
                    Keys.onDeletePressed: event => {
                        if (search.cursorPosition < search.text.length) {
                            event.accepted = false;
                            return;
                        }
                        const entry = panel.shown[list.currentIndex];
                        if (entry)
                            panel.drop(entry);
                    }

                    Label {
                        visible: !search.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: Theme.fluent || Theme.mac ? "Search clipboard" : Clips.entries.length + " items · Enter copies · Delete removes"
                        color: Theme.c.onSurfaceVariant
                        font.pixelSize: Theme.fluent ? Theme.font.body : Theme.font.title
                    }
                }

                Button {
                    id: wipe

                    visible: !Theme.fluent && (!Theme.mac || panel.all.length > 0)
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "delete_sweep"
                    text: panel.armed ? "Clear all?" : ""
                    active: panel.armed
                    onClicked: {
                        if (panel.armed) {
                            panel.armed = false;
                            Clips.wipe();
                        } else {
                            panel.armed = true;
                            disarm.restart();
                        }
                    }

                    Timer {
                        id: disarm

                        interval: 3000
                        onTriggered: panel.armed = false
                    }
                }
            }

            ListView {
                id: list

                anchors.top: bar.bottom
                anchors.bottom: preview.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                clip: true
                spacing: Theme.fluent ? 6 : 2
                reuseItems: true
                highlightMoveDuration: 0
                boundsBehavior: Flickable.StopAtBounds
                model: panel.shown

                delegate: Entry {
                    id: item

                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    card: Theme.fluent
                    icon: modelData.image ? "image" : "notes"
                    title: modelData.text.replace(/\s+/g, " ").slice(0, 160)
                    highlight: ListView.isCurrentItem
                    onClicked: panel.pick(modelData)

                    Button {
                        visible: !item.modelData.image
                        icon: "keep"
                        iconSize: 16
                        implicitWidth: 28
                        implicitHeight: 28
                        active: item.modelData.pin !== undefined
                        anchors.verticalCenter: parent.verticalCenter
                        onClicked: item.modelData.pin !== undefined ? Clips.unpin(item.modelData.pin) : Clips.pin(item.modelData)
                    }

                    Button {
                        visible: item.modelData.pin === undefined
                        icon: "close"
                        iconSize: 16
                        implicitWidth: 28
                        implicitHeight: 28
                        anchors.verticalCenter: parent.verticalCenter
                        onClicked: Clips.remove(item.modelData)
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: panel.shown.length === 0
                    text: panel.all.length ? "No matches" : Clips.history ? "Clipboard history is empty" : "Clipboard history is off"
                    color: Theme.c.onSurfaceVariant
                }
            }

            Rectangle {
                id: preview

                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: panel.picture ? Theme.size.pad : 0
                height: panel.picture ? 180 : 0
                visible: panel.picture
                radius: Theme.size.radius
                color: Theme.c.surfaceContainerHigh

                Image {
                    anchors.fill: parent
                    anchors.margins: 8
                    source: panel.picture ? Clips.preview : ""
                    sourceSize: Qt.size(560, 180)
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    cache: false
                }
            }
        }
    }
}
