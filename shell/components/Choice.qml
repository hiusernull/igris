import QtQuick
import qs.theme

Rectangle {
    id: root

    property var options: []
    property int current: -1
    property bool open: false
    property string placeholder: "Choose an app"

    signal picked(int index)

    function showMenu() {
        if (open || !enabled || !options.length)
            return;
        let top = root;
        while (top.parent && top.objectName !== "host")
            top = top.parent;
        open = true;
        popup.createObject(top, {control: root});
    }

    Component { id: popup; ChoiceMenu {} }
    enabled: options.length > 0
    opacity: enabled ? 1 : 0.6
    activeFocusOnTab: enabled && options.length > 0
    Keys.onPressed: event => {
        if (activeFocusOnTab && [Qt.Key_Space, Qt.Key_Return, Qt.Key_Enter, Qt.Key_Down].includes(event.key)) {
            showMenu();
            event.accepted = true;
        }
    }
    implicitWidth: Theme.mac ? Math.min(214, Math.max(132, label.implicitWidth + 42)) : Math.min(Theme.legacy ? 220 : 256, Math.max(Theme.legacy ? 120 : 160, label.implicitWidth + (Theme.legacy ? 32 : 48)))
    implicitHeight: Theme.legacy ? Math.max(22, Theme.font.body + 10) : Theme.mac ? Math.max(27, Theme.font.body + 10) : 32
    radius: Theme.mac ? 9 : Theme.size.control
    color: Theme.legacy ? "transparent" : area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.09) : Theme.alpha(Theme.c.onSurface, 0.06)
    border.width: Theme.legacy ? 0 : activeFocusOnTab && activeFocus ? 2 : 1
    border.color: activeFocus ? Theme.mac ? Theme.macAccent : Theme.c.onSurface : Theme.stroke

    Loader {
        active: Theme.legacy
        anchors.fill: parent

        sourceComponent: LegacyFace {
            field: true
            marked: root.activeFocus
            Item {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: 2
                width: 18
                height: parent.height - 4
                LegacyFace { down: root.open; hot: area.containsMouse }
                Text {
                    anchors.centerIn: parent
                    text: "▾"
                    font.pixelSize: 13
                    color: Theme.classic ? "#000000" : "#184d97"
                }
            }
        }
    }

    Label {
        id: label

        x: Theme.legacy ? 6 : 12
        width: parent.width - (Theme.legacy ? 29 : 39)
        anchors.verticalCenter: parent.verticalCenter
        text: root.options[root.current] ?? root.placeholder
        color: root.current < 0 ? Theme.c.onSurfaceVariant : Theme.c.onSurface
    }

    Icon {
        visible: !Theme.legacy
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        name: Theme.mac ? "unfold_more" : "keyboard_arrow_down"
        size: 14
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        onClicked: root.showMenu()
    }
}
