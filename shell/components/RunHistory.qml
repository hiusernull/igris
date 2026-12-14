import QtQuick
import qs.theme
import qs.services

ListView {
    id: history

    required property TextInput field
    property bool expanded: false
    readonly property int rowHeight: Theme.fluent ? 32 : 22

    function move(step) {
        if (!count)
            return;
        currentIndex = expanded ? Math.min(count - 1, Math.max(0, currentIndex + step)) : step > 0 ? 0 : count - 1;
        expanded = true;
        select(currentIndex);
    }

    function select(index) {
        field.text = Settings.runHistory[index];
        field.forceActiveFocus();
        field.selectAll();
    }

    visible: expanded && count > 0
    height: visible ? Math.min(count, 5) * rowHeight : 0
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    model: Settings.runHistory

    delegate: Rectangle {
        id: row

        required property int index
        required property string modelData

        width: history.width
        height: history.rowHeight
        color: area.containsMouse || ListView.isCurrentItem ? Theme.fluent ? Theme.c.primary : "#316ac5" : Theme.fluent ? Theme.c.surface : "white"

        Label {
            anchors.fill: parent
            anchors.leftMargin: 8
            anchors.rightMargin: 8
            text: row.modelData
            color: area.containsMouse || row.ListView.isCurrentItem ? Theme.fluent ? Theme.c.onPrimary : "white" : Theme.fluent ? Theme.c.onSurface : "black"
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                history.select(row.index);
                history.expanded = false;
            }
        }
    }
}
