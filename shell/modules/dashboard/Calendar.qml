import QtQuick
import qs.theme
import qs.components

Island {
    id: root

    property date today: new Date()
    property int shift: 0
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    readonly property var cells: {
        const first = (month.getDay() + 6) % 7;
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

    Column {
        anchors.fill: parent
        anchors.margins: Theme.size.pad
        spacing: 6

        Item {
            width: parent.width
            height: 24

            Label {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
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
                    icon: "chevron_left"
                    implicitWidth: 24
                    implicitHeight: 24
                    onClicked: root.shift--
                }

                Button {
                    icon: "chevron_right"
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
                model: ["M", "T", "W", "T", "F", "S", "S"]

                Label {
                    required property string modelData

                    width: parent.width / 7
                    height: 20
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.c.onSurfaceVariant
                    font.pixelSize: Theme.font.small
                }
            }

            Repeater {
                model: root.cells

                Rectangle {
                    required property int modelData
                    readonly property bool now: root.shift === 0 && modelData === root.today.getDate()

                    width: parent.width / 7
                    height: 20
                    radius: Theme.size.round
                    color: now ? Theme.c.primary : "transparent"

                    Label {
                        anchors.centerIn: parent
                        visible: parent.modelData > 0
                        text: parent.modelData
                        color: parent.now ? Theme.c.onPrimary : Theme.c.onSurface
                        font.pixelSize: Theme.font.small
                        font.family: Theme.font.mono
                    }
                }
            }
        }
    }
}
