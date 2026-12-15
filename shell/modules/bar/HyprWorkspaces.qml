import QtQuick
import Quickshell.I3
import qs.components
import qs.services
import qs.theme

HyprIsland {
    id: spaces

    required property string output
    required property int count
    readonly property var local: I3.workspaces.values.filter(w => w.monitor?.name === output)
    readonly property var current: local.find(w => w.focused || w.active)
    readonly property var desktops: {
        const list = local.map(w => ({ number: w.number, workspace: w }));
        const occupied = I3.workspaces.values.map(w => w.number);
        for (let n = 1; n <= 10; ++n)
            if (!occupied.includes(n))
                list.push({ number: n, workspace: null });
        list.sort((a, b) => a.number - b.number);
        return list;
    }
    readonly property int selected: Math.max(0, desktops.findIndex(d => d.workspace && d.workspace === current))
    readonly property int first: Math.max(0, Math.min(desktops.length - count, selected - Math.floor(count / 2)))

    function choose(index) {
        const target = desktops[index];
        if (!target || Panels.locked)
            return;
        Panels.close();
        if (target.workspace)
            target.workspace.activate();
        else
            I3.dispatch("workspace number " + target.number);
    }

    function scroll(direction) {
        choose((selected - direction + desktops.length) % desktops.length);
    }

    width: strip.implicitWidth + 10

    Row {
        id: strip

        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: Math.min(spaces.count, spaces.desktops.length)

            HyprButton {
                id: chip

                required property int index
                readonly property int position: spaces.first + index
                readonly property var desktop: spaces.desktops[position]
                readonly property bool urgent: desktop?.workspace?.urgent ?? false
                readonly property bool chosen: !!desktop?.workspace && spaces.selected === position

                embedded: true
                title: "Workspace " + (desktop?.workspace?.name || desktop?.number || "")
                width: chosen ? 38 : 26
                color: chosen ? Theme.c.primary : urgent ? Theme.c.error : Theme.alpha(Theme.c.primary, pressed ? 0.32 : hovered ? 0.22 : desktop?.workspace ? 0.12 : 0)
                onActivated: spaces.choose(position)
                wheelAction: direction => spaces.scroll(direction)
                Accessible.selected: chosen

                Label {
                    anchors.centerIn: parent
                    width: parent.width - 4
                    text: chip.desktop?.number > 0 ? chip.desktop.number : chip.desktop?.workspace?.name ?? ""
                    textFormat: Text.PlainText
                    horizontalAlignment: Text.AlignHCenter
                    font.family: Theme.font.mono
                    font.pixelSize: Math.min(15, Theme.font.body)
                    font.weight: chip.chosen ? Font.Bold : Font.Medium
                    color: chip.chosen ? Theme.c.onPrimary : chip.urgent ? Theme.c.onError : chip.desktop?.workspace || chip.hovered ? Theme.c.primary : Theme.c.onSurfaceVariant
                }
            }
        }
    }
}
