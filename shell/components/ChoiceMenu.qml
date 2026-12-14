import QtQuick
import qs.theme

MouseArea {
    id: root

    required property var control
    readonly property int stride: Math.max(Theme.legacy ? 20 : Theme.mac ? 29 : 34, Theme.font.body + 10)
    anchors.fill: parent
    z: 99
    focus: true
    onClicked: dismiss()
    onWheel: wheel => wheel.accepted = true
    Component.onCompleted: {
        forceActiveFocus();
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    function dismiss() {
        if (control) {
            control.open = false;
            control.forceActiveFocus();
        }
        destroy();
    }

    function choose(index) {
        if (index >= 0 && index < control.options.length)
            control.picked(index);
        dismiss();
    }

    Keys.onEscapePressed: dismiss()
    Keys.onUpPressed: list.decrementCurrentIndex()
    Keys.onDownPressed: list.incrementCurrentIndex()
    Keys.onReturnPressed: choose(list.currentIndex)
    Keys.onEnterPressed: choose(list.currentIndex)

    Connections {
        target: root.control
        function onVisibleChanged() {
            if (!root.control.visible)
                root.dismiss();
        }
    }

    Rectangle {
        readonly property point at: root.control.mapToItem(root, 0, 0)

        width: Math.min(parent.width - 16, Math.max(220, root.control.width + 20))
        height: Math.min(parent.height - 16, root.stride * Math.min(list.count, 11) + (Theme.legacy ? 4 : 10))
        x: Math.max(8, Math.min(parent.width - width - 8, at.x + root.control.width - width + 4))
        y: Theme.legacy ? Math.max(2, at.y + root.control.height + height < parent.height ? at.y + root.control.height : at.y - height)
           : Math.max(8, Math.min(parent.height - height - 8, at.y - Math.min(5, Math.max(0, root.control.current)) * root.stride - 5))
        radius: Theme.legacy ? 0 : Theme.mac ? 14 : Theme.size.overlay
        color: Theme.legacy ? "white" : Theme.mac ? Theme.alpha(Theme.macSurface, 1) : Theme.c.surfaceContainerHigh
        border.color: Theme.legacy ? Theme.c.outline : Theme.stroke

        Shade { visible: !Theme.legacy; radius: parent.radius; depth: 13 }
        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: Theme.legacy ? 2 : 5
            boundsBehavior: Flickable.StopAtBounds
            clip: true
            model: root.control.options
            currentIndex: Math.max(0, root.control.current)
            highlightMoveDuration: 0
            delegate: Rectangle {
                id: option
                required property int index
                required property string modelData
                readonly property bool selected: ListView.isCurrentItem
                width: list.width
                height: root.stride
                radius: Theme.legacy ? 0 : Theme.mac ? 9 : Theme.size.control
                color: selected ? Theme.mac ? Theme.macAccent : Theme.c.primary : "transparent"
                Icon {
                    visible: !Theme.legacy && option.index === root.control.current
                    name: "check"
                    x: 5
                    size: 16
                    anchors.verticalCenter: parent.verticalCenter
                    color: option.selected ? Theme.mac ? Theme.macInk : Theme.c.onPrimary : Theme.c.onSurface
                }
                Label {
                    x: Theme.legacy ? 4 : 26
                    width: parent.width - x - 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: option.modelData
                    color: option.selected ? Theme.mac ? Theme.macInk : Theme.c.onPrimary : Theme.c.onSurface
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: list.currentIndex = option.index
                    onClicked: root.choose(option.index)
                }
            }
        }
    }
}
