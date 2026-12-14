import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property string sub: ""
    property string query: ""
    property int order: 0
    property var defaults: ({})
    property var startup: []
    readonly property var apps: {
        const q = query.toLowerCase();
        const list = Search.apps.filter(a => q === "" || a.name.toLowerCase().includes(q));
        return order === 0 ? list.sort((a, b) => a.name.localeCompare(b.name)) : list.sort((a, b) => (Launches.counts[b.id] ?? 0) - (Launches.counts[a.id] ?? 0));
    }
    readonly property var kinds: [["browser", "Web browser", "public", ["WebBrowser"]], ["mail", "Email", "mail", ["Email"]], ["music", "Music player", "music_note", ["Audio", "Music", "Player"]], ["video", "Video player", "movie", ["Video", "Player"]], ["photos", "Photo viewer", "image", ["Graphics", "Viewer", "Photography"]], ["text", "Text editor", "description", ["TextEditor"]], ["files", "File manager", "folder", ["FileManager"]]]

    signal opened(string name)

    function candidates(categories) {
        return Search.apps.filter(a => (a.categories ?? []).some(c => categories.includes(c))).sort((a, b) => a.name.localeCompare(b.name));
    }

    function open(name) {
        opened(name);
    }

    onSubChanged: {
        if (sub === "Default apps")
            readDefaults.running = true;
        if (sub === "Startup")
            readStartup.running = true;
    }

    spacing: Theme.fluent ? 3 : 6

    Process {
        id: readDefaults

        command: ["igris", "defaults"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.defaults = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: readStartup

        command: ["igris", "startup"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.startup = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: write

        onExited: {
            readDefaults.running = root.sub === "Default apps";
            readStartup.running = root.sub === "Startup";
        }
    }

    Repeater {
        model: root.sub === "" ? [["apps", "Installed apps", "Uninstall and manage apps on your computer"], ["open_in_new", "Default apps", "Defaults for file and link types"], ["schedule", "Startup", "Apps that start automatically when you sign in"]] : []

        Entry {
            required property var modelData

            width: root.width
            card: true
            icon: modelData[0]
            title: Theme.mac && modelData[1] === "Startup" ? "Login Items" : modelData[1]
            detail: modelData[2]
            onClicked: root.open(modelData[1])

            Icon {
                name: "chevron_right"
                size: 16
            }
        }
    }

    Item {
        visible: root.sub === "Installed apps"
        width: root.width
        height: 40

        Rectangle {
            width: Theme.mac ? Math.max(60, root.width - sort.width - 10) : 300
            height: 32
            radius: Theme.size.control
            color: Theme.alpha(Theme.c.onSurface, 0.05)
            border.width: 1
            border.color: Theme.stroke

            TextInput {
                id: find

                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 34
                verticalAlignment: TextInput.AlignVCenter
                clip: true
                color: Theme.c.onSurface
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body
                onTextChanged: root.query = text

                Label {
                    visible: find.text === ""
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Search apps"
                    color: Theme.c.onSurfaceVariant
                }
            }

            Icon {
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 15
            }
        }

        Row {
            id: sort
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: "Sort by:"
                color: Theme.c.onSurfaceVariant
            }

            Choice {
                options: ["Name", "Most used"]
                current: root.order
                onPicked: index => root.order = index
            }
        }
    }

    Label {
        visible: root.sub === "Installed apps"
        text: root.apps.length + " apps found"
        color: Theme.c.onSurfaceVariant
    }

    Repeater {
        model: root.sub === "Installed apps" ? root.apps : []

        Rectangle {
            id: app

            required property var modelData

            width: root.width
            height: 60
            radius: Theme.size.radius
            color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
            border.width: 1
            border.color: Theme.stroke

            IconImage {
                id: art

                x: 16
                anchors.verticalCenter: parent.verticalCenter
                implicitSize: 28
                asynchronous: true
                source: Quickshell.iconPath(app.modelData.icon, "application-x-executable")
            }

            Column {
                anchors.left: art.right
                anchors.leftMargin: 14
                anchors.right: tools.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter

                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    text: app.modelData.name
                }

                Label {
                    width: parent.width
                    elide: Text.ElideRight
                    text: app.modelData.genericName || app.modelData.comment || app.modelData.id
                    color: Theme.c.onSurfaceVariant
                    font.pixelSize: Theme.font.small + 1
                }
            }

            Row {
                id: tools

                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Button {
                    icon: "folder_open"
                    onClicked: Quickshell.execDetached(["igris", "locate", app.modelData.id])
                }

                Button {
                    text: "Uninstall"
                    onClicked: Quickshell.execDetached(["igris", "remove", app.modelData.id])
                }
            }
        }
    }

    Repeater {
        model: root.sub === "Default apps" ? root.kinds : []

        Entry {
            id: kind

            required property var modelData
            readonly property var list: root.candidates(modelData[3])
            readonly property string chosen: root.defaults[modelData[0]] ?? ""

            width: root.width
            card: true
            interactive: !Theme.mac && defaultMenu.visible && defaultMenu.enabled
            icon: modelData[2]
            title: modelData[1]
            detail: Search.apps.find(a => a.id + ".desktop" === chosen || a.id === chosen)?.name ?? (chosen || "Not set")
            onClicked: defaultMenu.showMenu()

            Choice {
                id: defaultMenu
                visible: kind.list.length > 0
                options: kind.list.map(a => a.name)
                current: kind.list.findIndex(a => a.id + ".desktop" === kind.chosen || a.id === kind.chosen)
                onPicked: index => {
                    const id = kind.list[index].id;
                    write.command = ["igris", "defaults", "set", kind.modelData[0], id.endsWith(".desktop") ? id : id + ".desktop"];
                    write.running = true;
                }
            }
        }
    }

    Label {
        visible: root.sub === "Startup"
        width: root.width
        wrapMode: Text.WordWrap
        text: "Apps can be configured to start when you sign in. They start minimized or as a tray icon in most cases."
        color: Theme.c.onSurfaceVariant
        bottomPadding: 6
    }

    Repeater {
        model: root.sub === "Startup" ? root.startup : []

        Entry {
            id: item

            required property var modelData

            width: root.width
            card: true
            interactive: !Theme.mac && startup.visible && startup.enabled
            icon: "open_in_new"
            title: modelData.name
            detail: modelData.enabled ? "On" : "Off"
            onClicked: startup.toggled(!startup.checked)

            Switch {
                id: startup
                enabled: !write.running
                checked: item.modelData.enabled
                onToggled: value => {
                    write.command = ["igris", "startup", "set", item.modelData.id, value ? "on" : "off"];
                    write.running = true;
                }
            }
        }
    }
}
