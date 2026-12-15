import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "taskmgr"

    content: FocusScope {
        focus: true

        Panel {
            id: window

            objectName: "host"
            property string page: "processes"
            property bool max: false
            property string query: ""
            property string sort: "cpu"
            property string chosen: ""
            property string graph: "cpu"
            property var stats: ({
                    cpu: 0,
                    used: 0,
                    memory: 1,
                    count: 0,
                    groups: []
                })
            property var cpuHistory: []
            property var memoryHistory: []
            readonly property var rows: {
                const q = query.toLowerCase();
                const list = stats.groups.map(g => {
                    const entry = g.app ? DesktopEntries.heuristicLookup(g.name) : null;
                    return Object.assign({
                        label: entry?.name ?? g.name,
                        icon: entry?.icon ?? "",
                        desktopId: entry?.id ?? g.name
                    }, g);
                }).filter(g => q === "" || g.label.toLowerCase().includes(q) || g.name.toLowerCase().includes(q) || g.pids.some(p => String(p).startsWith(q)));
                const key = sort;
                list.sort((a, b) => key === "name" ? a.label.localeCompare(b.label) : b[key] - a[key]);
                return list;
            }
            readonly property var apps: rows.filter(r => r.app)
            readonly property var background: rows.filter(r => !r.app)
            readonly property var picked: stats.groups.find(g => g.name === chosen) ?? null

            function restore() {
                const state = Panels.take("taskmgr");
                if (!state)
                    return;
                page = state.page;
                max = state.max;
                sort = state.sort;
                graph = state.graph;
            }

            Component.onCompleted: restore()

            Connections {
                target: Panels
                function onOpenChanged() {
                    if (Panels.open === "taskmgr")
                        window.restore();
                }
            }

            function size(bytes) {
                return bytes >= 1073741824 ? (bytes / 1073741824).toFixed(1) + " GB" : (bytes / 1048576).toFixed(1) + " MB";
            }

            function heat(value) {
                return Theme.alpha("#f2c811", Math.min(0.55, 0.08 + value * 0.6));
            }

            function end() {
                if (!picked)
                    return;
                Quickshell.execDetached(["igris", "procs", "end"].concat(picked.pids.map(String)));
                chosen = "";
            }

            anchors.centerIn: parent
            width: max ? parent.width : Math.min(parent.width, grip.preferredWidth)
            height: max ? parent.height : Math.min(parent.height, grip.preferredHeight)

            ResizeGrip {
                id: grip
                panelKey: "taskmgr"
                visible: !window.max
                initialWidth: 1080
                initialHeight: 720
            }

            focus: true
            Keys.onDeletePressed: end()
            Keys.onEscapePressed: Panels.close()

            Process {
                running: true
                command: ["igris", "procs", "watch", "1500"]
                stdout: SplitParser {
                    onRead: line => {
                        try {
                            const next = JSON.parse(line);
                            window.stats = next;
                            window.cpuHistory = window.cpuHistory.concat([next.cpu / 100]).slice(-60);
                            window.memoryHistory = window.memoryHistory.concat([next.used / next.memory]).slice(-60);
                        } catch (e) {}
                    }
                }
            }

            Caption {
                id: titlebar

                icon: "monitoring"
                title: "Task Manager"
                max: window.max
                onMinimized: Panels.minimize("taskmgr", { page: window.page, max: window.max, sort: window.sort, graph: window.graph })
                onClosed: Panels.close()
                onToggled: window.max = !window.max
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: titlebar.verticalCenter
                width: Math.min(460, parent.width - 420)
                height: 30
                radius: Theme.size.control
                color: Theme.alpha(Theme.c.onSurface, 0.05)
                border.width: 1
                border.color: Theme.stroke

                Icon {
                    id: lens

                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    name: "search"
                    size: 15
                    color: Theme.c.onSurfaceVariant
                }

                TextInput {
                    id: find

                    anchors.left: lens.right
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    color: Theme.c.onSurface
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.body
                    onTextChanged: window.query = text
                    Keys.onEscapePressed: text === "" ? Panels.close() : text = ""

                    Label {
                        visible: find.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Type a name or PID to search"
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }

            Column {
                id: rail

                anchors.top: titlebar.bottom
                anchors.topMargin: 4
                x: 6
                width: 200
                spacing: 2

                Repeater {
                    model: [["processes", "apps", "Processes"], ["performance", "monitoring", "Performance"], ["history", "history", "App history"], ["startup", "speed", "Startup apps"], ["users", "people", "Users"], ["details", "list", "Details"], ["services", "extension", "Services"]]

                    Entry {
                        required property var modelData

                        width: rail.width
                        implicitHeight: 38
                        icon: modelData[1]
                        title: modelData[2]
                        highlight: window.page === modelData[0]
                        onClicked: window.page = modelData[0]
                    }
                }
            }

            Rectangle {
                id: body

                anchors.top: titlebar.bottom
                anchors.bottom: parent.bottom
                anchors.left: rail.right
                anchors.right: parent.right
                anchors.leftMargin: 6
                topLeftRadius: Theme.size.overlay
                bottomRightRadius: Theme.size.overlay
                color: Theme.alpha(Theme.c.onSurface, 0.03)
                border.width: 1
                border.color: Theme.stroke
                clip: true

                Item {
                    id: processes

                    visible: window.page === "processes"
                    anchors.fill: parent
                    anchors.margins: 1

                    Label {
                        x: 24
                        y: 16
                        text: "Processes"
                        font.pixelSize: Theme.font.title + 4
                        font.weight: Font.DemiBold
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        y: 14
                        spacing: 4

                        Button {
                            icon: "open_in_new"
                            text: "Run new task"
                            onClicked: Panels.search(">")
                        }

                        Button {
                            icon: "remove"
                            text: "End task"
                            opacity: window.picked ? 1 : 0.4
                            onClicked: window.end()
                        }
                    }

                    Item {
                        id: head

                        y: 60
                        width: parent.width
                        height: 52

                        Rectangle {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 1
                            color: Theme.stroke
                        }

                        Repeater {
                            model: [["name", "Name", ""], ["cpu", "CPU", Math.round(window.stats.cpu) + "%"], ["memory", "Memory", Math.round(window.stats.used / window.stats.memory * 100) + "%"]]

                            Item {
                                id: column

                                required property var modelData
                                required property int index

                                x: index === 0 ? 0 : head.width - (3 - index) * 130
                                width: index === 0 ? head.width - 260 : 130
                                height: head.height

                                Column {
                                    anchors.right: column.index === 0 ? undefined : parent.right
                                    anchors.left: column.index === 0 ? parent.left : undefined
                                    anchors.leftMargin: 24
                                    anchors.rightMargin: 16
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 8

                                    Label {
                                        anchors.right: column.index === 0 ? undefined : parent.right
                                        text: column.modelData[2]
                                        font.pixelSize: Theme.font.title + 2
                                    }

                                    Label {
                                        anchors.right: column.index === 0 ? undefined : parent.right
                                        text: column.modelData[1] + (window.sort === column.modelData[0] ? (column.index === 0 ? "  ⌃" : "  ⌄") : "")
                                        color: Theme.c.onSurfaceVariant
                                        font.pixelSize: Theme.font.small + 1
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: window.sort = column.modelData[0]
                                }

                                Rectangle {
                                    visible: column.index > 0
                                    width: 1
                                    height: parent.height
                                    color: Theme.stroke
                                }
                            }
                        }
                    }

                    ListView {
                        id: table

                        anchors.top: head.bottom
                        anchors.bottom: parent.bottom
                        width: parent.width
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: [{
                                section: "Apps (" + window.apps.length + ")"
                            }].concat(window.apps).concat([{
                                section: "Background processes (" + window.background.length + ")"
                            }]).concat(window.background)

                        delegate: Item {
                            id: row

                            required property var modelData

                            width: table.width
                            height: modelData.section ? 40 : 32

                            Label {
                                visible: row.modelData.section !== undefined
                                x: 24
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 6
                                text: row.modelData.section ?? ""
                                color: Theme.c.primary
                                font.weight: Font.DemiBold
                            }

                            Rectangle {
                                visible: !row.modelData.section
                                anchors.fill: parent
                                color: window.chosen === row.modelData.name ? Theme.alpha(Theme.c.primary, 0.16) : hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                                IconImage {
                                    id: glyph

                                    x: 24
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 16
                                    asynchronous: true
                                    source: row.modelData.section ? "" : WinArt.app({ id: row.modelData.desktopId, icon: row.modelData.icon }, row.modelData.name)
                                }

                                Label {
                                    anchors.left: glyph.right
                                    anchors.leftMargin: 10
                                    anchors.right: cpu.left
                                    anchors.verticalCenter: parent.verticalCenter
                                    elide: Text.ElideRight
                                    text: (row.modelData.label ?? "") + (row.modelData.pids && row.modelData.pids.length > 1 ? " (" + row.modelData.pids.length + ")" : "")
                                }

                                Rectangle {
                                    id: cpu

                                    x: parent.width - 260
                                    width: 130
                                    height: parent.height
                                    color: window.heat((row.modelData.cpu ?? 0) / 100)

                                    Label {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 16
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: (row.modelData.cpu ?? 0).toFixed(1) + "%"
                                    }
                                }

                                Rectangle {
                                    x: parent.width - 130
                                    width: 130
                                    height: parent.height
                                    color: window.heat((row.modelData.memory ?? 0) / window.stats.memory * 4)

                                    Label {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 16
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: window.size(row.modelData.memory ?? 0)
                                    }
                                }

                                MouseArea {
                                    id: hit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: mouse => {
                                        window.chosen = row.modelData.name;
                                        if (mouse.button === Qt.RightButton)
                                            window.end();
                                    }
                                }
                            }
                        }
                    }
                }

                Table {
                    visible: window.page === "history"
                    anchors.fill: parent
                    anchors.margins: 1
                    heading: "App history"
                    command: ["igris", "procs", "history"]
                    columns: [["name", "Name", 0], ["cpu", "CPU time", 0.5, v => Math.floor(v / 3600) + ":" + String(Math.floor(v / 60) % 60).padStart(2, "0") + ":" + String(v % 60).padStart(2, "0")], ["memory", "Memory now", 0.75, v => v > 0 ? (v / 1048576).toFixed(1) + " MB" : "Not running"]]
                }

                Table {
                    id: startupTable

                    visible: window.page === "startup"
                    anchors.fill: parent
                    anchors.margins: 1
                    heading: "Startup apps"
                    command: ["igris", "startup"]
                    columns: [["name", "Name", 0], ["id", "Entry", 0.45], ["enabled", "Status", 0.78]]
                    actions: [["enable", "check", "Enable"], ["disable", "block", "Disable"]]
                    onAct: (action, row) => {
                        toggle.command = ["igris", "startup", "set", row.id, action === "enable" ? "on" : "off"];
                        toggle.running = true;
                    }

                    Process {
                        id: toggle

                        onExited: startupTable.refresh()
                    }
                }

                Table {
                    id: detailTable

                    visible: window.page === "details"
                    anchors.fill: parent
                    anchors.margins: 1
                    heading: "Details"
                    command: ["igris", "procs", "details"]
                    every: 3000
                    columns: [["name", "Name", 0], ["pid", "PID", 0.34], ["status", "Status", 0.44], ["user", "User name", 0.57], ["cpu", "CPU", 0.72, v => Math.round(v) + "%"], ["memory", "Memory", 0.82, v => (v / 1048576).toFixed(1) + " MB"]]
                    actions: [["end", "remove", "End task"]]
                    onAct: (action, row) => Quickshell.execDetached(["igris", "procs", "end", String(row.pid)])
                }

                Table {
                    visible: window.page === "users"
                    anchors.fill: parent
                    anchors.margins: 1
                    heading: "Users"
                    command: ["igris", "procs", "users"]
                    every: 3000
                    columns: [["user", "User", 0], ["count", "Processes", 0.45], ["cpu", "CPU", 0.62, v => Math.round(v) + "%"], ["memory", "Memory", 0.78, v => (v / 1048576).toFixed(1) + " MB"]]
                }

                Table {
                    id: serviceTable

                    visible: window.page === "services"
                    anchors.fill: parent
                    anchors.margins: 1
                    heading: "Services"
                    command: ["igris", "services"]
                    columns: [["unit", "Name", 0], ["description", "Description", 0.38], ["sub", "Status", 0.8, v => v === "running" ? "Running" : v === "dead" || v === "exited" ? "Stopped" : v === "failed" ? "Failed" : v]]
                    actions: [["start", "play_arrow", "Start"], ["stop", "stop", "Stop"], ["restart", "restart_alt", "Restart"]]
                    onAct: (action, row) => {
                        control.command = ["igris", "services", action, row.unit];
                        control.running = true;
                    }

                    Process {
                        id: control

                        onExited: serviceTable.refresh()
                    }
                }

                Item {
                    visible: window.page === "performance"
                    anchors.fill: parent
                    anchors.margins: 1

                    Label {
                        x: 24
                        y: 16
                        text: "Performance"
                        font.pixelSize: Theme.font.title + 4
                        font.weight: Font.DemiBold
                    }

                    Column {
                        id: kinds

                        x: 12
                        y: 60
                        width: 220
                        spacing: 4

                        Repeater {
                            model: [["cpu", "CPU", Math.round(window.stats.cpu) + "%", window.cpuHistory], ["memory", "Memory", window.size(window.stats.used) + " / " + window.size(window.stats.memory) + " (" + Math.round(window.stats.used / window.stats.memory * 100) + "%)", window.memoryHistory]]

                            Rectangle {
                                id: kind

                                required property var modelData

                                width: kinds.width
                                height: 64
                                radius: Theme.size.control
                                color: window.graph === modelData[0] ? Theme.alpha(Theme.c.primary, 0.14) : pick.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                                Spark {
                                    id: mini

                                    x: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 64
                                    height: 44
                                    values: kind.modelData[3]
                                }

                                Column {
                                    anchors.left: mini.right
                                    anchors.leftMargin: 12
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter

                                    Label {
                                        text: kind.modelData[1]
                                        font.weight: Font.DemiBold
                                    }

                                    Label {
                                        width: parent.width
                                        elide: Text.ElideRight
                                        text: kind.modelData[2]
                                        color: Theme.c.onSurfaceVariant
                                        font.pixelSize: Theme.font.small + 1
                                    }
                                }

                                MouseArea {
                                    id: pick

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: window.graph = kind.modelData[0]
                                }
                            }
                        }
                    }

                    Item {
                        anchors.left: kinds.right
                        anchors.leftMargin: 24
                        anchors.right: parent.right
                        anchors.rightMargin: 24
                        anchors.top: kinds.top
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 24

                        Label {
                            id: heading

                            text: window.graph === "cpu" ? "CPU" : "Memory"
                            font.pixelSize: Theme.font.title + 8
                            font.weight: Font.DemiBold
                        }

                        Label {
                            anchors.left: parent.left
                            anchors.top: heading.bottom
                            anchors.topMargin: 12
                            text: window.graph === "cpu" ? "% Utilization over 90 seconds" : "Memory usage over 90 seconds"
                            color: Theme.c.onSurfaceVariant
                            font.pixelSize: Theme.font.small + 1
                        }

                        Spark {
                            id: big

                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: heading.bottom
                            anchors.topMargin: 36
                            height: parent.height - 180
                            values: window.graph === "cpu" ? window.cpuHistory : window.memoryHistory
                            grid: true
                        }

                        Row {
                            anchors.top: big.bottom
                            anchors.topMargin: 20
                            spacing: 40

                            Repeater {
                                model: window.graph === "cpu" ? [["Utilization", Math.round(window.stats.cpu) + "%"], ["Processes", String(window.stats.count)], ["Apps", String(window.apps.length)]] : [["In use", window.size(window.stats.used)], ["Available", window.size(window.stats.memory - window.stats.used)], ["Total", window.size(window.stats.memory)]]

                                Column {
                                    required property var modelData

                                    Label {
                                        text: parent.modelData[0]
                                        color: Theme.c.onSurfaceVariant
                                        font.pixelSize: Theme.font.small + 1
                                    }

                                    Label {
                                        text: parent.modelData[1]
                                        font.pixelSize: Theme.font.title + 4
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
