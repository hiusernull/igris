import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "clipboard"
    dim: true

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var shown: {
                const q = search.text.trim().toLowerCase();
                return q ? Clips.entries.filter(e => e.text.toLowerCase().includes(q)) : Clips.entries;
            }
            readonly property var current: shown[list.currentIndex] ?? null
            readonly property bool picture: (current?.image ?? false) && Clips.shown === current.id
            property bool armed: false

            onCurrentChanged: Clips.show(current)

            function pick(entry) {
                if (!entry)
                    return;
                Clips.copy(entry);
                Panels.close();
            }

            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.08
            width: 600
            height: Math.min(parent.height * 0.8, 120 + list.contentHeight + (picture ? 196 : 0))
            focus: true
            Component.onCompleted: Clips.refresh()

            Rectangle {
                id: bar

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                height: 48
                radius: Theme.size.round
                color: Theme.c.surfaceContainerHigh

                Icon {
                    id: glyph

                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: "content_paste_search"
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
                    font.pixelSize: Theme.font.title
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
                            Clips.remove(entry);
                    }

                    Label {
                        visible: !search.text
                        anchors.verticalCenter: parent.verticalCenter
                        text: Clips.entries.length + " items · Enter copies · Delete removes"
                        color: Theme.c.onSurfaceVariant
                        font.pixelSize: Theme.font.title
                    }
                }

                Button {
                    id: wipe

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
                spacing: 2
                reuseItems: true
                highlightMoveDuration: 0
                boundsBehavior: Flickable.StopAtBounds
                model: panel.shown

                delegate: Entry {
                    id: item

                    required property var modelData
                    required property int index

                    width: ListView.view.width
                    icon: modelData.image ? "image" : "notes"
                    title: modelData.text.replace(/\s+/g, " ").slice(0, 160)
                    highlight: ListView.isCurrentItem
                    onClicked: panel.pick(modelData)

                    Button {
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
                    text: Clips.entries.length ? "No matches" : "Clipboard history is empty"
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
