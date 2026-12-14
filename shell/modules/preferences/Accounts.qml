import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property var info: ({
            user: "",
            name: "",
            admin: false,
            host: ""
        })
    property bool picking: false
    readonly property var folders: [["Pictures", Quickshell.env("HOME") + "/Pictures"], ["Wallpapers", Theme.wallpaper.substring(0, Theme.wallpaper.lastIndexOf("/"))], ["Downloads", Quickshell.env("HOME") + "/Downloads"]].filter(f => f[1])
    property int place: 0
    readonly property string folder: folders[place]?.[1] ?? ""

    spacing: Theme.fluent ? 3 : 6
    Component.onCompleted: read.running = true

    Process {
        id: read

        command: ["igris", "account"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.info = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Row {
        spacing: 20
        bottomPadding: 12

        Avatar {
            size: 96
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Label {
                text: root.info.name || root.info.user
                font.pixelSize: Theme.font.title + 6
                font.weight: Font.DemiBold
            }

            Label {
                text: "Local account"
                color: Theme.c.onSurfaceVariant
            }

            Label {
                text: root.info.admin ? "Administrator" : "Standard user"
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    Label {
        bottomPadding: 4
        text: "Account settings"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac
        icon: "image"
        title: "Choose a file"
        detail: "Adjust your photo"
        onClicked: root.picking = !root.picking

        Choice {
            width: Theme.mac ? Math.min(150, root.width * 0.31) : implicitWidth
            options: root.folders.map(f => f[0])
            current: root.place
            onPicked: index => {
                root.place = index;
                root.picking = true;
            }
        }

        Button {
            text: root.picking ? "Close" : Theme.mac ? "Browse…" : "Browse photos"
            onClicked: root.picking = !root.picking
        }

        Button {
            text: Theme.mac ? "" : "Remove"
            icon: Theme.mac ? "delete" : ""
            onClicked: Quickshell.execDetached(["igris", "account", "face"])
        }
    }

    Rectangle {
        visible: root.picking
        width: root.width
        height: Math.min(332, Math.ceil(Math.max(1, photos.count) / Math.floor(root.width / 108)) * 108 + 16)
        radius: Theme.size.radius
        color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Label {
            visible: photos.count === 0
            anchors.centerIn: parent
            text: "No pictures found"
            color: Theme.c.onSurfaceVariant
        }

        GridView {
            anchors.fill: parent
            anchors.margins: 8
            cellWidth: 108
            cellHeight: 108
            clip: true
            cacheBuffer: 0
            boundsBehavior: Flickable.StopAtBounds
            model: FolderListModel {
                id: photos

                folder: root.picking ? "file://" + root.folder : ""
                nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp"]
                showDirs: false
                sortField: FolderListModel.Time
            }

            delegate: Item {
                id: photo

                required property string filePath

                width: 108
                height: 108

                ClippingRectangle {
                    anchors.fill: parent
                    anchors.margins: 4
                    radius: Theme.size.control
                    color: Theme.c.surfaceContainerHigh
                    border.width: hit.containsMouse ? 2 : 0
                    border.color: Theme.c.primary

                    Image {
                        Component.onCompleted: if (Theme.mac) parent = photo
                        anchors.margins: Theme.mac ? 7 : 0
                        clip: Theme.mac
                        anchors.fill: parent
                        source: "file://" + photo.filePath
                        sourceSize.width: 200
                        sourceSize.height: 200
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                    }
                }

                MouseArea {
                    id: hit

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Quickshell.execDetached(["igris", "account", "face", photo.filePath]);
                        root.picking = false;
                    }
                }
            }
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "key"
        title: "Sign-in options"
        detail: "Lock screen, screen timeout and password on wake"
        onClicked: Panels.settings("power")

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "password"
        title: "Password"
        detail: "Change the password you use to sign in and unlock"
        interactive: false

        Button {
            text: "Change"
            onClicked: Quickshell.execDetached(["igris", "term", "passwd"])
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: false
        icon: "computer"
        title: "Device name"
        detail: root.info.host

        Label {
            text: root.info.user + "@" + root.info.host
            color: Theme.c.onSurfaceVariant
        }
    }
}
