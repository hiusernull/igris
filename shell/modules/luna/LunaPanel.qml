import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunapanel"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property int index: 0
        readonly property var pages: [
            { name: "Appearance and Themes", page: "lunadisplay", icon: "preferences-desktop-theme" },
            { name: "Network and Internet Connections", page: "lunanet", icon: "network-wired" },
            { name: "Sounds and Audio Devices", page: "lunasound", icon: "audio-volume-high" },
            { name: "Printers and Faxes", page: "lunaprint", icon: "printer" },
            { name: "User Accounts", page: "lunaaccount", icon: "avatar-default" },
            { name: "Date, Time, Language, and Regional Options", page: "lunadate", icon: "x-office-calendar" },
            { name: "System", page: "lunaabout", icon: "computer" },
            { name: "All Settings", page: "preferences", icon: "preferences-system" }
        ]

        function open(page) {
            Panels.at = parent ? parent.width / 2 : 0;
            if (page === "preferences")
                Panels.settings("themes");
            else
                Panels.open = page;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: index = (index + pages.length - 1) % pages.length
        Keys.onDownPressed: index = (index + 1) % pages.length
        Keys.onReturnPressed: open(pages[index].page)
        Keys.onEnterPressed: open(pages[index].page)

        LunaBox {
            title: "Control Panel"
            boxWidth: 520
            boxHeight: 412

            Text {
                id: lead

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: "Pick a category."
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                id: list

                anchors.top: lead.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                clip: true
                model: scope.pages
                currentIndex: scope.index
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index
                    width: list.width
                    height: 40
                    radius: 2
                    color: scope.index === index ? Luna.highlight : "transparent"

                    IconImage {
                        id: icon

                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 24
                        source: Quickshell.iconPath(row.modelData.icon, "preferences-system")
                    }

                    Text {
                        anchors.left: icon.right
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.name
                        color: scope.index === row.index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        wrapMode: Text.WordWrap
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: scope.index = row.index
                        onClicked: {
                            scope.index = row.index;
                            scope.open(row.modelData.page);
                        }
                    }
                }
            }
        }
    }
}
