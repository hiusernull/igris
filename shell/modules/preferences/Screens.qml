import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property string chosen: ""
    readonly property var output: Displays.list.find(o => o.name === chosen) ?? active.find(o => o.focused) ?? active[0] ?? Displays.list[0] ?? null
    readonly property var active: Displays.list.filter(o => o.active)
    readonly property var light: Brightness.device(output?.name)
    readonly property bool software: light?.kind === "software"
    readonly property var scales: [1, 1.25, 1.5, 1.75, 2]
    readonly property var sizes: {
        if (!output)
            return [];
        const seen = [];
        for (const m of output.modes ?? []) {
            const key = m.width + " × " + m.height;
            if (!seen.includes(key))
                seen.push(key);
        }
        if (seen.length === 0 && output.current_mode)
            seen.push(output.current_mode.width + " × " + output.current_mode.height);
        return seen.sort((a, b) => parseInt(b) - parseInt(a));
    }
    readonly property string size: output?.current_mode ? output.current_mode.width + " × " + output.current_mode.height : ""
    readonly property var rates: {
        if (!output?.current_mode)
            return [];
        const m = output.current_mode;
        const list = (output.modes ?? []).filter(x => x.width === m.width && x.height === m.height).map(x => x.refresh);
        return Array.from(new Set(list.length ? list : [m.refresh])).sort((a, b) => b - a);
    }
    readonly property var turns: [["normal", "Landscape"], ["90", "Portrait"], ["180", "Landscape (flipped)"], ["270", "Portrait (flipped)"]]

    function hz(refresh) {
        return refresh > 0 ? (refresh / 1000).toFixed(refresh % 1000 === 0 ? 0 : 2) + " Hz" : "Default";
    }

    spacing: Theme.fluent ? 3 : 6
    Component.onCompleted: {
        Displays.refresh();
        Brightness.refresh();
        Qt.callLater(lift);
    }

    Rectangle {
        visible: Displays.list.length > 1
        width: parent.width
        height: 200
        radius: Theme.size.radius
        color: Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Item {
            id: stage

            readonly property var bounds: {
                const list = root.active;
                if (!list.length)
                    return {x0: 0, y0: 0, w: 1, h: 1};
                const x0 = Math.min(...list.map(o => o.rect.x)), y0 = Math.min(...list.map(o => o.rect.y));
                const x1 = Math.max(...list.map(o => o.rect.x + o.rect.width)), y1 = Math.max(...list.map(o => o.rect.y + o.rect.height));
                return {
                    x0,
                    y0,
                    w: Math.max(1, x1 - x0),
                    h: Math.max(1, y1 - y0)
                };
            }
            readonly property real k: Math.min((width - 40) / bounds.w, (height - 40) / bounds.h)

            anchors.fill: parent

            Repeater {
                model: root.active

                Rectangle {
                    required property var modelData
                    required property int index

                    x: (stage.width - stage.bounds.w * stage.k) / 2 + (modelData.rect.x - stage.bounds.x0) * stage.k
                    y: (stage.height - stage.bounds.h * stage.k) / 2 + (modelData.rect.y - stage.bounds.y0) * stage.k
                    width: modelData.rect.width * stage.k - 4
                    height: modelData.rect.height * stage.k - 4
                    radius: Theme.size.control
                    color: root.output?.name === modelData.name ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.14)

                    activeFocusOnTab: true
                    Accessible.role: Accessible.RadioButton
                    Accessible.name: modelData.name
                    Accessible.checked: root.output?.name === modelData.name
                    Accessible.onPressAction: root.chosen = modelData.name
                    Keys.onReturnPressed: root.chosen = modelData.name
                    Keys.onSpacePressed: root.chosen = modelData.name
                    border.width: activeFocus ? 2 : 0
                    border.color: Theme.c.onSurface
                    Label {
                        anchors.centerIn: parent
                        text: String(parent.index + 1)
                        font.pixelSize: 28
                        color: root.output?.name === parent.modelData.name ? Theme.c.onPrimary : Theme.c.onSurface
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.chosen = parent.modelData.name
                    }
                }
            }
        }
    }

    Entry {
        visible: Displays.list.length > 1
        width: parent.width
        card: true
        title: "Display"
        icon: "desktop_windows"
        detail: [root.output?.make, root.output?.model].filter(s => s && s !== "Unknown").join(" ")
        onClicked: picker.showMenu()

        Choice {
            id: picker
            options: Displays.list.map(o => o.name + (o.active ? "" : " (off)"))
            current: Displays.list.indexOf(root.output)
            onPicked: index => root.chosen = Displays.list[index].name
        }
    }

    Entry {
        visible: !!root.output?.active
        width: parent.width
        card: true
        interactive: false
        icon: "brightness_6"
        title: root.software ? "Screen dimming" : "Brightness"
        detail: root.software ? "Software only · 20–100%" : root.light?.kind === "ddc" ? "DDC/CI" : root.light ? "Backlight" : "Checking display…"

        Slider {
            width: Math.min(180, root.width * 0.3)
            enabled: !!root.light
            Accessible.name: "Brightness on " + (root.output?.name ?? "")
            value: Brightness.level(root.output?.name)
            onMoved: value => Brightness.adjust(root.output.name, value)
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: 46
            text: root.light ? Math.round(Brightness.level(root.output?.name) * 100) + "%" : "—"
            horizontalAlignment: Text.AlignRight
        }
    }

    Label {
        visible: !!Brightness.failure
        text: Brightness.failure
        color: Theme.c.error
        width: parent.width
        wrapMode: Text.Wrap
    }

    Entry {
        visible: root.active.length > 1
        width: parent.width
        card: true
        icon: "desktop_windows"
        title: "Link brightness"
        detail: "Apply changes to all active displays"
        onClicked: Settings.syncBrightness = !Settings.syncBrightness
        Switch {
            checked: Settings.syncBrightness
            onToggled: v => Settings.syncBrightness = v
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Scale & layout"
        font.weight: Font.DemiBold
    }

    Entry {
        width: parent.width
        card: true
        interactive: !Theme.mac && scaleMenu.visible && scaleMenu.enabled
        icon: "search"
        title: "Scale"
        detail: "Change the size of text, apps and other items"
        onClicked: scaleMenu.showMenu()

        Choice {
            id: scaleMenu
            enabled: !!root.output?.active && options.length > 0
            options: root.scales.map(s => Math.round(s * 100) + "%" + (s === 1.25 ? " (Recommended)" : ""))
            current: root.scales.findIndex(s => Math.abs(s - (root.output?.scale ?? 1)) < 0.01)
            onPicked: index => Displays.set(root.output.name, "scale " + root.scales[index])
        }
    }

    Entry {
        width: parent.width
        card: true
        interactive: !Theme.mac && sizeMenu.visible && sizeMenu.enabled
        icon: "fullscreen"
        title: "Display resolution"
        detail: "Adjust the resolution to fit your connected display"
        onClicked: sizeMenu.showMenu()

        Choice {
            id: sizeMenu
            enabled: !!root.output?.active && options.length > 0
            options: root.sizes
            current: root.sizes.indexOf(root.size)
            onPicked: index => Displays.set(root.output.name, "mode " + root.sizes[index].replace(" × ", "x"))
        }
    }

    Entry {
        width: parent.width
        card: true
        interactive: !Theme.mac && rotationMenu.visible && rotationMenu.enabled
        icon: "autorenew"
        title: "Display orientation"
        onClicked: rotationMenu.showMenu()

        Choice {
            id: rotationMenu
            enabled: !!root.output?.active && options.length > 0
            options: root.turns.map(t => t[1])
            current: Math.max(0, root.turns.findIndex(t => t[0] === root.output?.transform))
            onPicked: index => Displays.set(root.output.name, "transform " + root.turns[index][0])
        }
    }

    Entry {
        width: parent.width
        card: true
        interactive: !Theme.mac && rateMenu.visible && rateMenu.enabled
        icon: "speed"
        title: "Refresh rate"
        detail: "A higher rate gives smoother motion"
        onClicked: rateMenu.showMenu()

        Choice {
            id: rateMenu
            enabled: !!root.output?.active && options.length > 0
            options: root.rates.map(r => root.hz(r))
            current: root.rates.indexOf(root.output?.current_mode?.refresh ?? 0)
            onPicked: index => Displays.set(root.output.name, `mode ${root.output.current_mode.width}x${root.output.current_mode.height}@${(root.rates[index] / 1000).toFixed(3)}Hz`)
        }
    }

    Entry {
        visible: Displays.list.length > 1
        width: parent.width
        card: true
        interactive: false
        icon: "desktop_access_disabled"
        title: root.output?.active ? "Disconnect this display" : "Connect this display"
        detail: root.output?.active && root.active.length < 2 ? "Keep at least one display active" : root.output?.name ?? ""

        Button {
            enabled: !!root.output && (!root.output.active || root.active.length > 1)
            text: root.output?.active ? "Disconnect" : "Connect"
            onClicked: Displays.set(root.output.name, root.output.active ? "disable" : "enable")
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Brightness & color"
        font.weight: Font.DemiBold
    }

    function lift() {
        if (!Displays.pending || sheet)
            return;
        let top = root;
        while (top.parent && top.objectName !== "host")
            top = top.parent;
        sheet = ask.createObject(top);
    }

    property var sheet: null

    Connections {
        target: Displays

        function onPendingChanged() {
            if (Displays.pending) {
                root.lift();
            } else if (root.sheet) {
                root.sheet.destroy();
                root.sheet = null;
            }
        }
    }

    Component.onDestruction: if (sheet)
        sheet.destroy()

    Component {
        id: ask

        MouseArea {
            anchors.fill: parent
            z: 100

            Rectangle {
                anchors.fill: parent
                color: Theme.alpha("#000000", 0.4)
            }

            Rectangle {
                anchors.centerIn: parent
                width: 460
                height: 180
                radius: Theme.size.overlay
                color: Theme.c.surfaceContainerHigh
                border.width: 1
                border.color: Theme.stroke

                Shade {
                    radius: parent.radius
                }

                Column {
                    x: 24
                    y: 24
                    width: parent.width - 48
                    spacing: 10

                    Label {
                        text: "Keep these display settings?"
                        font.pixelSize: Theme.font.title + 4
                        font.weight: Font.DemiBold
                    }

                    Label {
                        width: parent.width
                        wrapMode: Text.WordWrap
                        text: "Reverting to previous display settings in " + Displays.left + " seconds."
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 72
                    bottomLeftRadius: parent.radius
                    bottomRightRadius: parent.radius
                    color: Theme.alpha(Theme.c.onSurface, 0.04)

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 24
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8

                        Button {
                            text: "Keep changes"
                            active: true
                            onClicked: Displays.keep()
                        }

                        Button {
                            text: "Revert"
                            onClicked: Displays.revert()
                        }
                    }
                }
            }
        }
    }
}
