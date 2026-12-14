import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunapanel"
    when: Theme.layout === "luna"
    dim: false

    content: FocusScope {
        id: scope

        property int index: 0
        property bool classic: false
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
                Panels.settings("home");
            else
                Panels.open = page;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: index = (index + pages.length - list.columns) % pages.length
        Keys.onDownPressed: index = (index + list.columns) % pages.length
        Keys.onLeftPressed: index = (index + pages.length - 1) % pages.length
        Keys.onRightPressed: index = (index + 1) % pages.length
        Keys.onReturnPressed: open(pages[index].page)
        Keys.onEnterPressed: open(pages[index].page)
        Keys.onTabPressed: classic = !classic

        LunaBox {
            title: "Control Panel"
            icon: "preferences-system"
            boxWidth: 770
            boxHeight: 456

            Rectangle {
                anchors.fill: parent
                anchors.margins: -9
                gradient: Gradient {
                    GradientStop { position: 0; color: "#779ee7" }
                    GradientStop { position: 1; color: "#5271c8" }
                }
            }

            Column {
                id: links

                visible: parent.width >= 620
                width: 168
                x: 5
                y: 12
                spacing: 16

                Repeater {
                    model: ["Control Panel", "See Also"]
                    delegate: Rectangle {
                        id: group

                        required property string modelData
                        required property int index
                        width: links.width
                        height: rows.implicitHeight + 38
                        radius: 4
                        color: "#d6dff7"
                        border.color: "#deeaff"

                        Rectangle {
                            x: 1
                            y: 1
                            width: parent.width - 2
                            height: 24
                            radius: 3
                            gradient: Gradient {
                                orientation: Gradient.Horizontal
                                GradientStop { position: 0; color: "white" }
                                GradientStop { position: 1; color: "#c6d8fa" }
                            }
                            Text {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                text: group.modelData
                                color: "#2056aa"
                                font.family: Luna.face
                                font.pixelSize: Luna.text
                                font.bold: true
                            }
                        }

                        Column {
                            id: rows

                            x: 8
                            y: 30
                            width: parent.width - 16
                            Repeater {
                                model: group.index === 0 ? [[scope.classic ? "Switch to Category View" : "Switch to Classic View", "preferences-system", ""]] : [["Help and Support", "help-browser", "keys"], ["System Information", "computer", "lunaabout"]]
                                delegate: Item {
                                    required property var modelData
                                    height: 24
                                    width: rows.width
                                    LunaIcon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        size: 16
                                        name: parent.modelData[1]
                                    }
                                    Text {
                                        x: 20
                                        width: parent.width - x
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: parent.modelData[0]
                                        color: "#164eba"
                                        font.family: Luna.face
                                        font.pixelSize: Luna.text
                                        font.underline: link.containsMouse
                                        elide: Text.ElideRight
                                    }
                                    MouseArea {
                                        id: link
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: parent.modelData[2] ? scope.open(parent.modelData[2]) : scope.classic = !scope.classic
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.leftMargin: links.visible ? links.width + 26 : 4
                anchors.topMargin: 12
                anchors.bottomMargin: 8
                radius: 3
                color: scope.classic ? "#ffffff" : "#637ed1"
                border.color: "#92b1f4"

                LunaButton {
                    id: viewButton
                    visible: !links.visible
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    y: 16
                    label: scope.classic ? "Category View" : "Classic View"
                    onClicked: scope.classic = !scope.classic
                }

                Text {
                    x: 18
                    y: 16
                    width: parent.width - x - (viewButton.visible ? viewButton.width + 18 : 8)
                    elide: Text.ElideRight
                    text: scope.classic ? "Control Panel" : "Pick a category"
                    color: scope.classic ? Luna.ink : "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text + 10
                    font.bold: true
                }

                GridView {
                    id: list

                    readonly property int columns: scope.classic ? Math.max(1, Math.floor(width / 113)) : width >= 420 ? 2 : 1
                    anchors.fill: parent
                    anchors.margins: 12
                    anchors.topMargin: 58
                    cellWidth: width / columns
                    cellHeight: scope.classic ? 121 : 74
                    clip: true
                    model: scope.pages
                    currentIndex: scope.index
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Item {
                        id: row
                        required property var modelData
                        required property int index
                        width: list.cellWidth
                        height: list.cellHeight

                        LunaIcon {
                            x: scope.classic ? (parent.width - width) / 2 : 8
                            y: scope.classic ? 6 : 12
                            size: scope.classic ? 38 : 46
                            name: row.modelData.icon
                        }

                        Text {
                            x: scope.classic ? 4 : 66
                            y: scope.classic ? 52 : (parent.height - height) / 2
                            width: parent.width - x - 4
                            horizontalAlignment: scope.classic ? Text.AlignHCenter : Text.AlignLeft
                            text: row.modelData.name
                            color: scope.classic ? (scope.index === row.index ? "#0646c0" : "black") : "white"
                            elide: Text.ElideRight
                            maximumLineCount: 4
                            wrapMode: Text.WordWrap
                            font.family: Luna.face
                            font.pixelSize: Luna.text + (scope.classic ? 0 : 2)
                            font.bold: !scope.classic
                            font.underline: scope.index === row.index
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: scope.index = row.index
                            onClicked: scope.open(row.modelData.page)
                        }
                    }
                }
            }
        }
    }
}
