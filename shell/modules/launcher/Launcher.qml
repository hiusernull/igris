import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services
import "../../lib/fuzzy.js" as Fuzzy

Overlay {
    name: "launcher"
    dim: true

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
            readonly property var results: Fuzzy.rank(input.text, apps, Settings.launcherResults)
            readonly property string answer: Fuzzy.calc(input.text) ?? ""
            property int index: 0

            function launch(entry) {
                if (!entry)
                    return;
                entry.execute();
                Panels.close();
            }

            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.12
            width: 560
            height: column.implicitHeight + Theme.size.pad * 2
            focus: true

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: Theme.size.gap

                Rectangle {
                    width: parent.width
                    height: 48
                    radius: Theme.size.round
                    color: Theme.c.surfaceContainerHigh

                    Icon {
                        id: glass

                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.answer ? "calculate" : "search"
                        size: 20
                        color: Theme.c.onSurfaceVariant
                    }

                    TextInput {
                        id: input

                        anchors.left: glass.right
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        focus: true
                        color: Theme.c.onSurface
                        selectionColor: Theme.c.primary
                        selectedTextColor: Theme.c.onPrimary
                        font.family: Theme.font.sans
                        font.pixelSize: Theme.font.title
                        clip: true
                        onTextChanged: panel.index = 0
                        Keys.onDownPressed: panel.index = Math.min(panel.results.length - 1, panel.index + 1)
                        Keys.onUpPressed: panel.index = Math.max(0, panel.index - 1)
                        Keys.onTabPressed: panel.index = (panel.index + 1) % Math.max(1, panel.results.length)
                        Keys.onReturnPressed: {
                            if (panel.answer) {
                                Quickshell.clipboardText = panel.answer;
                                Panels.close();
                            } else {
                                panel.launch(panel.results[panel.index]);
                            }
                        }

                        Label {
                            visible: !input.text
                            text: "Search apps or type math"
                            color: Theme.c.onSurfaceVariant
                            font.pixelSize: Theme.font.title
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Rectangle {
                    visible: panel.answer !== ""
                    width: parent.width
                    height: 52
                    radius: Theme.size.radius
                    color: Theme.c.primaryContainer

                    Label {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        text: "= " + panel.answer
                        color: Theme.c.onPrimaryContainer
                        font.pixelSize: Theme.font.title + 4
                        font.family: Theme.font.mono
                    }

                    Label {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Enter to copy"
                        color: Theme.c.onPrimaryContainer
                        font.pixelSize: Theme.font.small
                    }
                }

                Repeater {
                    model: panel.answer ? [] : panel.results

                    AppItem {
                        required property var modelData
                        required property int index

                        width: column.width
                        entry: modelData
                        selected: index === panel.index
                        onHovered: panel.index = index
                        onActivated: panel.launch(modelData)
                    }
                }
            }
        }
    }
}
