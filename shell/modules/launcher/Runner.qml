import QtQuick
import qs.components
import qs.services
import qs.theme

Overlay {
    id: overlay

    name: "runner"
    when: Theme.plasma

    content: FocusScope {
        focus: true

        Panel {
            id: runnerPanel

            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(610, parent.width)
            height: Math.min(parent.height, field.height + 22 + (field.query ? 8 + Math.max(1, Math.min(7, resultsView.count)) * resultsView.cellHeight : modes.height + 5))
            radius: Theme.size.radius
            color: Theme.c.surfaceContainer

            Shade { radius: runnerPanel.radius }

            Connections {
                target: overlay
                function onOpenChanged() {
                    if (overlay.open)
                        field.start("");
                }
            }

            KdeSearch {
                id: field

                x: 10
                y: 10
                width: parent.width - 20
                runner: true
                targetView: resultsView
                hint: "Search applications or calculate…"
                Component.onCompleted: start("")
            }

            Row {
                id: modes

                visible: !field.query
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: field.bottom
                anchors.topMargin: 5
                spacing: 3

                Repeater {
                    model: [[">", "Run command"], [":", "Actions"], ["?", "Web search"], [".", "Emoji"]]

                    Button {
                        required property var modelData
                        text: modelData[0] + (runnerPanel.width > 480 * Theme.font.zoom ? "  " + modelData[1] : "")
                        Accessible.name: modelData[1]
                        radius: Theme.size.control
                        onClicked: field.start(modelData[0])
                    }
                }
            }

            KdeResults {
                id: resultsView

                anchors.top: field.bottom
                anchors.topMargin: 8
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 12
                x: 10
                width: parent.width - 20
                visible: !!field.query
                query: field.query
                model: field.matches
                emptyText: field.empty
            }
        }
    }
}
