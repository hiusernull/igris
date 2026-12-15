import QtQuick
import qs.theme
import qs.services
import qs.components

HyprIsland {
    id: button

    required property string title
    property string panel: ""
    property string glyph: ""
    property color ink: highlighted || hovered ? Theme.c.primary : Theme.c.onSurface
    property var alternate: null
    property var middle: null
    property var wheelAction: null

    signal activated

    function activate() {
        if (panel)
            Panels.toggle(panel);
        else
            activated();
    }

    implicitWidth: height
    hovered: area.containsMouse
    pressed: area.pressed
    highlighted: panel !== "" && Panels.open === panel
    Accessible.role: Accessible.Button
    Accessible.name: title
    Accessible.onPressAction: activate()

    Icon {
        visible: !!button.glyph
        anchors.centerIn: parent
        name: button.glyph
        color: button.ink
        size: button.embedded ? 18 : 20
    }

    MouseArea {
        id: area

        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | (button.alternate ? Qt.RightButton : 0) | (button.middle ? Qt.MiddleButton : 0)
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                button.alternate();
            else if (mouse.button === Qt.MiddleButton)
                button.middle();
            else
                button.activate();
        }
        onWheel: wheel => {
            if (button.wheelAction && wheel.angleDelta.y)
                button.wheelAction(Math.sign(wheel.angleDelta.y));
            else
                wheel.accepted = false;
        }
    }
}
