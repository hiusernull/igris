import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services
import qs.modules.macos

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var active: ToplevelManager.activeToplevel
    readonly property var entry: active ? DesktopEntries.heuristicLookup(active.appId) : null
    readonly property string app: entry?.name || active?.appId || "Files"

    function actions(key) {
        const top = active;
        const application = entry;
        const terminal = ["New Terminal", () => Quickshell.execDetached(["foot"]), "⌘ ↵"];
        const files = ["Home", () => Mac.reveal(Settings.home), "⇧ ⌘ O"];
        const settings = ["System Settings…", () => Panels.toggle("preferences"), "⌘ ,"];
        const search = ["Spotlight Search", () => Panels.toggle("launcher"), "⌘ Space"];
        const overview = ["Mission Control", () => Panels.toggle("taskview"), "⌃ ↑"];
        const close = top && ["Close Window", () => top.close(), "⌘ W"];
        const windows = ToplevelManager.toplevels.values.map(t => [t.title || t.appId, () => Windows.raise(t), t === top ? "✓" : ""]);
        switch (key) {
        case "Igris":
            return [["About This Computer", () => Panels.settings("about")], [], settings,
                ["Appearance…", () => Panels.settings("appearance")], ["Use Coastal Wallpaper", () => Mac.backdrop()], [],
                ["Lock Screen", () => Panels.locked = true, "⌃ ⌘ L"], ["Sleep, Restart or Shut Down…", () => Panels.toggle("session")]];
        case "Application":
            return [application && ["Open " + app, () => Search.launch(application)], !top && files, settings, [],
                top && ["Minimize", () => I3.dispatch("move scratchpad"), "⌘ M"], close, ["Applications", () => Panels.toggle("apps")]];
        case "File":
            return [files, terminal, ["Applications", () => Panels.toggle("apps")], [], ["Take Screenshot…", () => Panels.toggle("capture"), "⇧ ⌘ S"], close];
        case "Edit":
            return [["Clipboard History", () => Panels.toggle("clipboard"), "⇧ ⌘ V"],
                ["Emoji & Symbols", () => Panels.search("."), "⌘ ."]];
        case "View":
            return [overview, ["Control Center", () => Panels.toggle("dashboard"), "⌘ A"], ["Notification Center", () => Panels.toggle("center")], [],
                Mac.liquid && ["Show Dock", () => Mac.showDock = !Mac.showDock, Mac.showDock ? "✓" : ""],
                ["Dock Magnification", () => Mac.magnify = !Mac.magnify, Mac.magnify ? "✓" : ""],
                ["Dark Mode", () => Quickshell.execDetached(["igris", "mode"]), Theme.mode === "dark" ? "✓" : ""],
                ["Change Wallpaper…", () => Panels.toggle("walls")]];
        case "Go":
            return [search, [], files].concat(Places.list.filter(p => p.path && p.path !== Settings.home).map(p => [p.name, () => Mac.reveal(p.path)]));
        case "Window":
            return [overview, ["New Desktop", () => Quickshell.execDetached(["igris", "desktop", "new"])],
                top && ["Toggle Full Screen", () => top.fullscreen = !top.fullscreen, "⌘ F"],
                top && ["Minimize", () => I3.dispatch("move scratchpad"), "⌘ M"], windows.length ? [] : null].concat(windows);
        default:
            return [search, ["Keyboard Shortcuts", () => Panels.toggle("keys"), "⌘ F1"], ["About Igris", () => Panels.settings("about")]];
        }
    }

    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.size.bar
    exclusiveZone: implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top
    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        color: Settings.transparency && !Settings.contrast ? "transparent" : "#232632"
    }

    component ItemButton: Rectangle {
        id: control

        property string caption: ""
        property string glyph: ""
        property string panel: ""
        property bool bold: false
        signal clicked
        height: Mac.liquid ? 23 : root.implicitHeight - 4
        width: Mac.liquid && glyph === "toggle_on" ? 44 : glyph ? 32 : Math.min(label.implicitWidth, bold ? 158 : 194) + 18
        radius: Mac.liquid ? height / 2 : 8
        color: Mac.liquid && panel === "dashboard" && Panels.open === panel ? "#5adbbba4" : hit.containsMouse || (panel && Panels.open === panel) ? "#36ffffff" : "transparent"
        onClicked: if (panel) Panels.toggle(panel)

        Label {
            id: label
            anchors.centerIn: parent
            width: parent.width - 14
            horizontalAlignment: Text.AlignHCenter
            text: control.caption
            color: "white"
            font.weight: control.bold ? Font.Bold : Font.Medium
            style: Text.Raised
            styleColor: "#60000000"
        }

        Icon {
            anchors.centerIn: parent
            name: control.glyph
            visible: control.panel !== "dashboard" || control.glyph !== "toggle_on"
            fill: 1
            color: "white"
        }

        Column {
            visible: control.glyph === "toggle_on"
            anchors.centerIn: parent
            spacing: 2
            Repeater {
                model: 2
                Rectangle {
                    required property int index
                    width: 16
                    height: 6
                    radius: 3
                    color: index ? "transparent" : "white"
                    border.color: "white"
                    Rectangle {
                        x: parent.index ? 10 : 1
                        y: 1
                        width: 4
                        height: 4
                        radius: 2
                        color: parent.index ? "white" : "#35425f"
                    }
                }
            }
        }

        MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            onClicked: control.clicked()
        }
    }

    Row {
        id: menus
        x: 9
        anchors.verticalCenter: parent.verticalCenter

        Repeater {
            model: ["Igris", "Application", "File", "Edit", "View", "Go", "Window", "Help"]

            ItemButton {
                required property string modelData
                required property int index

                visible: index === 0 || (index === 1 ? status.x > 212 : index <= Math.floor((status.x - 196) / 69) + 1)
                caption: index === 0 ? "" : index === 1 ? root.app : modelData
                glyph: index === 0 ? "cloud" : ""
                bold: index === 1
                onClicked: Mac.menu(modelData, root.actions(modelData), this, root.screen)
            }
        }
    }

    Row {
        id: status

        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: Mac.liquid ? 4 : 0

        Tray { window: root; visible: root.width > 900; anchors.verticalCenter: parent.verticalCenter }
        ItemButton { visible: Record.active; caption: "● " + Record.elapsed; onClicked: Record.stop() }
        ItemButton { visible: Settings.dnd; glyph: "bedtime"; onClicked: Settings.dnd = false }
        ItemButton { visible: Media.player !== null; glyph: "play_circle"; panel: "dashboard" }
        ItemButton { visible: Keyboard.names.length > 1; caption: Keyboard.short; panel: "layouts" }
        ItemButton { visible: Power.present; glyph: Power.icon; panel: "battery"; rotation: 90 }
        ItemButton { visible: root.width > 510; glyph: Net.icon; panel: "wifi" }
        ItemButton { visible: !Mac.liquid; glyph: "search"; panel: "launcher" }
        ItemButton { glyph: "toggle_on"; panel: "dashboard" }
        ItemButton { visible: Mac.liquid; glyph: "search"; panel: "launcher" }
        ItemButton {
            caption: Qt.formatDateTime(clock.date, (Settings.showDate && root.width > 680 ? "ddd MMM d   " : "") + (Settings.clock24 ? "HH:mm" : "h:mm AP"))
            panel: "center"
        }
        Rectangle {
            visible: Mac.liquid && !!Mac.activity
            anchors.verticalCenter: parent.verticalCenter
            width: 7
            height: 7
            radius: 4
            color: Mac.recording ? "#c297ff" : "#ffab28"
            border.color: "#52000000"
        }
    }
}
