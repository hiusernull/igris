import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.theme

Item {
    id: root

    required property var item
    readonly property string kind: item.art ?? item.entry?.id ?? ""
    readonly property bool loose: ["downloads", "trash"].includes(kind)
    readonly property bool terminal: ["foot", "footclient", "btop"].includes(kind)
    readonly property bool photo: kind === "imv" || kind === "pictures"
    readonly property bool dark: terminal || kind === "org.neovim.nvim"
    readonly property bool nativeArt: ["files", "settings", "downloads", "trash"].includes(kind)
    readonly property bool plain: !nativeArt && !terminal && !photo && !item.run

    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 2
        anchors.bottomMargin: -2
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        radius: width * 0.25
        color: "#38081831"
        visible: !root.loose
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.nativeArt
        radius: width * 0.25
        gradient: Gradient {
            GradientStop { position: 0; color: root.dark ? "#515764" : "#ffffff" }
            GradientStop { position: 1; color: root.dark ? "#090b0f" : "#e8edf5" }
        }
        border.width: 1
        border.color: root.dark ? "#abb0bc" : "#ddffffff"
    }

    Image {
        anchors.fill: parent
        source: root.nativeArt ? Qt.resolvedUrl("../../assets/mac/" + root.kind + ".svg") : ""
        sourceSize.width: 96
        sourceSize.height: 96
        smooth: true
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: Math.round(parent.width * 0.9)
        visible: root.plain
        source: visible ? Quickshell.iconPath(root.item.entry?.icon || root.item.appId, "application-x-executable") : ""
    }

    Loader {
        anchors.fill: parent
        sourceComponent: root.kind === "calendar" ? calendar : root.kind === "apps" ? apps : root.photo ? flower : root.terminal ? consoleIcon : null
    }

    Component {
        id: calendar
        Item {
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Label {
                y: parent.height * 0.07
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDateTime(clock.date, "ddd").toUpperCase()
                color: "#fa383d"
                font.pixelSize: Math.round(parent.height * 0.24)
                font.weight: Font.Bold
            }
            Label {
                y: parent.height * 0.24
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDateTime(clock.date, "d")
                color: "#151619"
                font.pixelSize: Math.round(parent.height * 0.61)
                font.weight: Font.Light
            }
        }
    }

    Component {
        id: apps
        Item {
            Grid {
                anchors.centerIn: parent
                columns: 3
                spacing: Math.floor(parent.width / 17)
                Repeater {
                    model: ["#fa5167", "#fc9d15", "#2f9bff", "#5cc754", "#9368fe", "#fa4578", "#4698f3", "#32c7c1", "#ffb623"]
                    Rectangle {
                        id: square
                        required property color modelData
                        width: Math.round(root.width * 0.21)
                        height: width
                        radius: width / 3
                        gradient: Gradient {
                            GradientStop { position: 0; color: Qt.lighter(square.modelData, 1.2) }
                            GradientStop { position: 1; color: square.modelData }
                        }
                    }
                }
            }
        }
    }

    Component {
        id: flower
        Item {
            Repeater {
                model: ["#ffa620", "#ff5218", "#f31462", "#ae3cc7", "#317aff", "#03c5dd", "#51ca4f", "#f1d600"]
                Rectangle {
                    required property int index
                    required property color modelData
                    width: parent.width * 0.26
                    height: parent.height * 0.42
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.08
                    radius: width / 2
                    transformOrigin: Item.Bottom
                    rotation: index * 45
                    color: modelData
                    opacity: 0.8
                }
            }
        }
    }

    Component {
        id: consoleIcon
        Item {
            Label {
                visible: root.kind !== "btop"
                x: parent.width * 0.14
                y: parent.height * 0.06
                text: ">_"
                color: "white"
                font.family: Theme.font.mono
                font.pixelSize: parent.width * 0.48
            }
            Icon {
                visible: root.kind === "btop"
                anchors.centerIn: parent
                size: parent.width * 0.86
                name: "monitoring"
                color: "#54f599"
            }
        }
    }
}
