import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.components
import qs.services
import qs.theme

LazyLoader {
    active: Panels.open === "macmenu" && !Panels.locked

    PanelWindow {
        id: host

        screen: Quickshell.screens.find(s => s.name === Mac.monitor) ?? Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "igris-macmenu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: Panels.close()
        }

        Glass {
            id: menu

            function run(row) {
                if (!row?.length)
                    return;
                Panels.close();
                row[1]();
            }

            function step(by) {
                let i = list.currentIndex;
                for (let n = 0; n < Mac.choices.length; n++) {
                    i = (i + by + Mac.choices.length) % Mac.choices.length;
                    if (Mac.choices[i].length) {
                        list.currentIndex = i;
                        return;
                    }
                }
            }

            width: Math.min(parent.width - 16, 292)
            height: Math.min(parent.height - 118, list.contentHeight + 12)
            x: Math.max(8, Math.min(Mac.anchor - (Mac.fromDock ? width / 2 : 0), parent.width - width - 8))
            y: Mac.fromDock ? parent.height - height - 90 : Theme.size.bar + 3
            radius: 17
            focus: true
            Keys.onEscapePressed: Panels.close()
            Keys.onDownPressed: step(1)
            Keys.onUpPressed: step(-1)
            Keys.onReturnPressed: run(Mac.choices[list.currentIndex])
            Keys.onEnterPressed: run(Mac.choices[list.currentIndex])

            ListView {
                id: list

                anchors.fill: parent
                anchors.margins: 6
                clip: true
                model: Mac.choices
                currentIndex: -1
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: cell

                    required property var modelData
                    required property int index
                    readonly property bool line: !modelData.length
                    readonly property bool chosen: index === list.currentIndex && !line

                    width: list.width
                    height: line ? 11 : 29
                    radius: 9
                    color: chosen ? "#087ff5" : "transparent"

                    Rectangle {
                        visible: cell.line
                        anchors.centerIn: parent
                        width: parent.width - 18
                        height: 1
                        color: Theme.alpha(Theme.c.onSurface, 0.16)
                    }

                    Label {
                        x: 10
                        height: parent.height
                        width: shortcut.x - x - 8
                        text: cell.modelData[0] ?? ""
                        textFormat: Text.PlainText
                        color: cell.chosen ? "white" : Theme.c.onSurface
                    }

                    Label {
                        id: shortcut

                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        height: parent.height
                        text: cell.modelData[2] ?? ""
                        color: cell.chosen ? "white" : Theme.c.onSurfaceVariant
                    }

                    MouseArea {
                        enabled: !cell.line
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: list.currentIndex = cell.index
                        onClicked: menu.run(cell.modelData)
                    }
                }
            }
        }
    }
}
