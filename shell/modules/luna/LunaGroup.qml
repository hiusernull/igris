import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "group"
    when: Theme.layout === "luna"
    dim: false

    content: FocusScope {
        id: scope

        property int program: 0
        readonly property int windows: ToplevelManager.toplevels.values.length
        readonly property var group: {
            const count = windows;
            if (count < 0)
                return [];
            const item = Luna.tasks().find(task => task.key === Luna.key);
            return item ? item.windows : [];
        }

        function step(direction) {
            if (group.length === 0)
                return;
            program = (program + direction + group.length) % group.length;
        }

        function pick() {
            const top = group[program];
            if (!top)
                return;
            Windows.raise(top);
            Panels.close();
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        onGroupChanged: if (program >= group.length)
            program = 0
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: step(-1)
        Keys.onDownPressed: step(1)
        Keys.onReturnPressed: pick()
        Keys.onEnterPressed: pick()

        Rectangle {
            id: menu

            anchors.bottom: parent.bottom
            x: Math.max(0, Math.min(Panels.at - width / 2, parent.width - width))
            width: 240
            height: Math.min(280, Math.max(48, scope.group.length * 28 + 28))
            color: Luna.paper
            border.width: 2
            border.color: Luna.blueEdge

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 6
                text: Luna.title || "Windows"
                color: Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
                font.bold: true
            }

            Text {
                anchors.centerIn: parent
                visible: scope.group.length === 0
                width: parent.width - 16
                text: "No windows in this group"
                color: Luna.ink
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                id: list

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 4
                height: parent.height - 26
                visible: scope.group.length > 0
                clip: true
                model: scope.group
                currentIndex: scope.program
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index
                    width: list.width
                    height: 26
                    radius: 2
                    color: scope.program === index ? Luna.highlight : "transparent"

                    IconImage {
                        id: icon

                        x: 4
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 16
                        source: Quickshell.iconPath(row.modelData.appId, "application-x-executable")
                    }

                    Text {
                        anchors.left: icon.right
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.title || "Untitled"
                        color: scope.program === row.index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                        font.bold: row.modelData.activated
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            scope.program = row.index;
                            scope.pick();
                        }
                    }
                }
            }
        }
    }
}
