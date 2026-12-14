import QtQuick
import qs.theme
import qs.services

Rectangle {
    id: root

    default property alias content: holder.data
    property bool open: false
    property bool boxed: false
    property bool marked: true
    property int pad: 10
    readonly property bool hovered: area.containsMouse

    signal clicked
    signal middleClicked
    signal rightClicked(real at)
    signal scrolled(int delta)

    implicitWidth: holder.childrenRect.width + pad * 2
    implicitHeight: Theme.size.bar - (Theme.fluent ? 8 : Theme.layout === "dock" || Theme.layout === "gnome" ? 4 : 0)
    radius: Theme.fluent ? Theme.size.control : 6
    color: open ? Theme.alpha(Theme.c.onSurface, 0.12) : area.pressed ? Theme.alpha(Theme.c.onSurface, 0.05) : hovered ? Theme.alpha(Theme.c.onSurface, 0.08) : boxed ? Theme.alpha(Theme.c.onSurface, 0.04) : "transparent"
    border.width: boxed ? 1 : 0
    border.color: Theme.alpha(Theme.c.outlineVariant, open ? 0.9 : 0.5)

    Behavior on color {
        ColorAnimation {
            duration: Theme.anim.fast
        }
    }

    Item {
        id: holder

        x: root.pad
        width: childrenRect.width
        height: parent.height
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 2
        width: root.open && root.marked ? 16 : 0
        height: 3
        radius: 2
        color: Theme.c.primary

        Behavior on width {
            NumberAnimation {
                duration: Theme.anim.fast
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => mouse.button === Qt.MiddleButton ? root.middleClicked() : mouse.button === Qt.RightButton ? root.rightClicked(mouse.x - root.pad) : root.clicked()
        onWheel: wheel => root.scrolled(wheel.angleDelta.y > 0 ? 1 : -1)
    }
}
