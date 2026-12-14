import QtQuick
import qs.theme
import qs.services

Row {
    id: pager
    required property var bar
    readonly property int limit: bar.compact ? 2 : 4
    readonly property int first: Math.max(0, bar.workspaces.indexOf(bar.current) - limit + 1)
    spacing: 3
    height: bar.controlHeight

    Repeater {
        model: pager.bar.workspaces.slice(pager.first, pager.first + pager.limit)
        PlasmaButton {
            id: desktop
            required property var modelData
            bar: pager.bar
            title: "Desktop " + modelData.name
            width: bar.compact ? 29 : 34
            height: 25
            anchors.verticalCenter: parent.verticalCenter
            selected: bar.current === modelData
            color: modelData.urgent ? Theme.alpha(Theme.c.error, 0.26) : Theme.alpha(Theme.c.primary, selected ? 0.24 : hovered ? 0.18 : 0.06)
            border.width: 1
            border.color: selected ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.25)
            radius: 3
            onActivated: {
                Panels.close();
                modelData.activate();
            }
            middle: () => bar.desktop("new")
            alternate: () => bar.menu("workspaces", desktop)
            wheelAction: direction => bar.cycle(direction)

            Text {
                anchors.centerIn: parent
                width: parent.width - 4
                text: desktop.modelData.number > 0 ? desktop.modelData.number : desktop.modelData.name
                textFormat: Text.PlainText
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                color: desktop.selected ? Theme.c.primary : Theme.c.onSurface
                font.family: Theme.font.sans
                font.pixelSize: 12
                font.bold: desktop.selected
            }
        }
    }

    PlasmaButton {
        id: add
        bar: pager.bar
        title: "Virtual Desktops"
        width: 21
        glyph: bar.workspaces.length > pager.limit ? "more_horiz" : "add"
        onActivated: bar.menu("workspaces", add)
        alternate: () => Panels.toggle("taskview")
        middle: () => bar.desktop("new")
        wheelAction: direction => bar.cycle(direction)
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: 25
        color: Theme.alpha(Theme.c.onSurface, 0.25)
    }
}
