import QtQuick
import qs.theme
import qs.components
import qs.services

Island {
    id: root

    property date today: new Date()
    property int shift: 0
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    readonly property var cells: {
        const first = (month.getDay() - Settings.weekStart + 7) % 7;
        const days = new Date(month.getFullYear(), month.getMonth() + 1, 0).getDate();
        const out = [];
        for (let i = 0; i < 42; i++) {
            const day = i - first + 1;
            out.push(day >= 1 && day <= days ? day : 0);
        }
        return out;
    }

    color: Theme.c.surfaceContainer

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => root.shift += event.angleDelta.y > 0 ? -1 : 1
    }

    Item {
        id: heading

        visible: Theme.fluent
        width: parent.width
        height: visible ? 48 : 0

        Label {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: Qt.formatDate(root.today, "dddd, MMMM d")
            font.weight: Font.DemiBold
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.stroke
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: Theme.size.pad
        anchors.topMargin: Theme.size.pad + heading.height
        spacing: 6

        Item {
            width: parent.width
            height: 24

            Label {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Theme.fluent ? 4 : 0
                text: Qt.formatDate(root.month, "MMMM yyyy")
                font.weight: Font.DemiBold
            }

            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter

                Button {
                    visible: root.shift !== 0
                    icon: "today"
                    implicitWidth: 24
                    implicitHeight: 24
                    onClicked: root.shift = 0
                }

                Button {
                    icon: Theme.fluent ? "keyboard_arrow_up" : "chevron_left"
                    implicitWidth: 24
                    implicitHeight: 24
                    onClicked: root.shift--
                }

                Button {
                    icon: Theme.fluent ? "keyboard_arrow_down" : "chevron_right"
                    implicitWidth: 24
                    implicitHeight: 24
                    onClicked: root.shift++
                }
            }
        }

        Grid {
            columns: 7
            width: parent.width

            Repeater {
                readonly property var names: Theme.fluent ? ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"] : ["S", "M", "T", "W", "T", "F", "S"]

                model: names.slice(Settings.weekStart).concat(names.slice(0, Settings.weekStart))

                Label {
                    required property string modelData

                    width: parent.width / 7
                    height: Theme.mac ? 25 : Theme.fluent ? 32 : 20
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.c.onSurfaceVariant
                    font.pixelSize: Theme.font.small
                }
            }

            Repeater {
                model: root.cells

                Item {
                    required property int modelData
                    readonly property bool now: root.shift === 0 && modelData === root.today.getDate()

                    width: parent.width / 7
                    height: Theme.mac ? 31 : Theme.fluent ? 36 : 20

                    Rectangle {
                        anchors.centerIn: parent
                        width: Theme.mac ? 27 : Theme.fluent ? 32 : parent.width
                        height: Theme.mac ? 27 : Theme.fluent ? 32 : parent.height
                        radius: Theme.size.round
                        color: parent.now ? (Theme.mac ? "#f34448" : Theme.c.primary) : day.containsMouse && parent.modelData > 0 && Theme.fluent ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"
                    }

                    MouseArea {
                        id: day

                        anchors.fill: parent
                        hoverEnabled: Theme.fluent
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: parent.modelData > 0
                        text: parent.modelData
                        color: parent.now ? (Theme.mac ? "white" : Theme.c.onPrimary) : Theme.c.onSurface
                        font.pixelSize: Theme.fluent || Theme.mac ? Theme.font.body : Theme.font.small
                        font.family: Theme.fluent || Theme.mac ? Theme.font.sans : Theme.font.mono
                    }
                }
            }
        }
    }
}
