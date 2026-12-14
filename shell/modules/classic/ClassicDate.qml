import QtQuick
import qs.services

ClassicDialog {
    id: calendar
    required property date today
    property int shift: 0
    readonly property date month: new Date(today.getFullYear(), today.getMonth() + shift, 1)
    title: "Date/Time Properties"
    icon: "time"
    frameWidth: 288
    frameHeight: 286
    Keys.onLeftPressed: --shift
    Keys.onRightPressed: ++shift

    ClassicButton { x: 12; y: 10; width: 23; text: "‹"; onClicked: --calendar.shift }
    ClassicText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 15
        text: Qt.formatDate(calendar.month, "MMMM yyyy")
        font.bold: true
    }
    ClassicButton { x: parent.width - 35; y: 10; width: 23; text: "›"; onClicked: ++calendar.shift }

    Bevel {
        x: 12
        y: 41
        width: parent.width - 24
        height: 154
        sunken: true
        face: "white"

        Grid {
            anchors.centerIn: parent
            columns: 7
            Repeater {
                model: 49
                Rectangle {
                    id: cell
                    required property int index
                    readonly property int day: index - 6 - (calendar.month.getDay() - Settings.weekStart + 7) % 7
                    readonly property bool current: !calendar.shift && day === calendar.today.getDate()
                    width: 36
                    height: 21
                    color: current ? "#0a246a" : index < 7 ? "#d4d0c8" : "white"

                    ClassicText {
                        anchors.centerIn: parent
                        color: cell.current ? "white" : "black"
                        text: cell.index < 7 ? Qt.formatDate(new Date(2023, 0, 1 + cell.index + Settings.weekStart), "ddd") :
                            cell.day > 0 && cell.day <= new Date(calendar.month.getFullYear(), calendar.month.getMonth() + 1, 0).getDate() ? cell.day : ""
                    }
                }
            }
        }
    }
    ClassicText {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 201
        text: Qt.formatDateTime(calendar.today, Settings.clock24 ? "dddd, d MMMM  HH:mm" : "dddd, d MMMM  h:mm AP")
    }
    Row {
        y: 227
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        ClassicButton { text: "Today"; onClicked: calendar.shift = 0 }
        ClassicButton { text: "Settings..."; onClicked: Panels.settings("time") }
        ClassicButton { text: "Close"; onClicked: Panels.close() }
    }
}
