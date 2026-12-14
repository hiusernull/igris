import QtQuick
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: button

    required property var bar
    required property string title
    property string glyph: ""
    property string popup: ""
    property bool selected: popup !== "" && Panels.open === popup
    property color ink: Theme.c.onSurface
    property var alternate: null
    property var middle: null
    property var wheelAction: null
    readonly property bool hovered: pointer.containsMouse
    readonly property bool down: pointer.pressed
    readonly property bool tinted: selected || hovered || down

    signal activated

    implicitWidth: 28
    implicitHeight: bar.controlHeight
    radius: 4
    color: tinted ? Theme.alpha(Theme.c.primary, down ? 0.32 : selected ? 0.2 : 0.12) : "transparent"
    border.width: tinted ? 1 : 0
    border.color: Theme.alpha(Theme.c.primary, selected ? 0.7 : 0.4)
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.onPressAction: activate()

    function activate() {
        if (popup) {
            Panels.at = mapToItem(bar.contentItem, width / 2, 0).x;
            Panels.toggle(popup);
        } else {
            activated();
        }
    }

    Icon {
        anchors.centerIn: parent
        name: button.glyph
        color: button.ink
        size: 19
        visible: !!button.glyph
    }

    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        onEntered: button.bar.offerHint(button)
        onExited: button.bar.clearHint(button)
        onPressed: button.bar.clearHint(button)
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                button.activate();
            else if (mouse.button === Qt.MiddleButton) {
                if (button.middle)
                    button.middle();
            } else if (button.alternate) {
                button.alternate();
            } else {
                button.bar.menu("panel", button);
            }
        }
        onWheel: wheel => {
            if (button.wheelAction && wheel.angleDelta.y)
                button.wheelAction(wheel.angleDelta.y > 0 ? 1 : -1);
            else
                wheel.accepted = false;
        }
    }
}
