import QtQuick

Item {
    id: bar
    required property var view
    readonly property real extent: view ? Math.max(0, view.contentHeight - view.height) : 0
    readonly property real origin: view?.originY ?? 0
    readonly property real offset: view ? Math.max(0, Math.min(extent, view.contentY - origin)) : 0

    function move(to) {
        if (!view)
            return;
        view.cancelFlick();
        view.contentY = origin + Math.max(0, Math.min(extent, to));
    }

    visible: extent > 0
    width: 16

    component Arrow: Bevel {
        id: arrow
        required property int direction
        readonly property var scrollbar: parent
        width: scrollbar.width
        height: width
        sunken: button.pressed

        Column {
            anchors.centerIn: parent
            Repeater {
                model: 4
                Rectangle {
                    required property int index
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 1 + 2 * (arrow.direction < 0 ? index : 3 - index)
                    height: 1
                    color: "black"
                }
            }
        }

        MouseArea {
            id: button
            anchors.fill: parent
            onPressed: arrow.scrollbar.move(arrow.scrollbar.offset + arrow.direction * 21)
            Timer {
                interval: 90
                repeat: true
                running: button.pressed && button.containsMouse
                onTriggered: arrow.scrollbar.move(arrow.scrollbar.offset + arrow.direction * 21)
            }
        }
    }

    Arrow { direction: -1 }
    Arrow { direction: 1; anchors.bottom: parent.bottom }

    Rectangle {
        id: track
        y: bar.width
        width: bar.width
        height: Math.max(0, bar.height - 2 * y)
        color: "#eae8e4"
        readonly property real travel: height - thumb.height

        MouseArea {
            anchors.fill: parent
            onPressed: mouse => bar.move(bar.offset + (mouse.y < thumb.y ? -1 : 1) * bar.view.height)
        }

        Bevel {
            id: thumb
            width: track.width
            height: bar.extent > 0 ? Math.min(track.height, Math.max(15, Math.round(track.height * bar.view.height / bar.view.contentHeight))) : track.height
            y: bar.extent > 0 ? Math.round(track.travel * bar.offset / bar.extent) : 0

            MouseArea {
                property real grip
                anchors.fill: parent
                onPressed: mouse => grip = mouse.y
                onPositionChanged: mouse => {
                    if (pressed && track.travel > 0)
                        bar.move((mapToItem(track, mouse.x, mouse.y).y - grip) * bar.extent / track.travel);
                }
            }
        }
    }

    WheelHandler {
        onWheel: event => bar.move(bar.offset - event.angleDelta.y * 0.35)
    }
}
