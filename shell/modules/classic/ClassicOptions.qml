import QtQuick
import qs.services

ClassicDialog {
    id: options
    readonly property bool display: Panels.open === "classicDisplay"
    property bool first: display ? Settings.classicIcons : Settings.classicQuick
    property bool second: display ? Settings.classicSolid : Settings.classicClock

    title: display ? "Display Properties" : "Taskbar and Start Menu Properties"
    icon: display ? "desktop" : "taskbar"
    frameWidth: 367
    frameHeight: 290

    function save() {
        if (display) {
            Settings.classicIcons = first;
            Settings.classicSolid = second;
        } else {
            Settings.classicQuick = first;
            Settings.classicClock = second;
        }
    }

    Keys.onReturnPressed: {
        save();
        Panels.close();
    }
    ClassicText { x: 15; y: 12; text: options.display ? "Desktop" : "Taskbar options" }

    Bevel {
        x: 11
        y: 32
        width: parent.width - 22
        height: 80
        sunken: true
        face: "#008080"

        ClassicIcon {
            visible: options.display ? options.first : Settings.classicIcons
            x: 10
            y: 9
            icon: "computer"
            size: 32
        }

        Rectangle {
            x: 2
            y: parent.height - 26
            width: parent.width - 4
            height: 24
            color: "#d4d0c8"
            Bevel {
                x: 2
                y: 2
                height: 21
                width: 56
                ClassicIcon { x: 4; y: 2; icon: "flag" }
                ClassicText { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Start"; font.bold: true }
            }
            ClassicIcon { x: 71; y: 4; icon: "desktop"; visible: options.display ? Settings.classicQuick : options.first }
            ClassicText {
                anchors.right: parent.right
                anchors.rightMargin: 9
                height: parent.height
                visible: options.display ? Settings.classicClock : options.second
                text: Qt.formatTime(new Date(), Settings.clock24 ? "HH:mm" : "h:mm AP")
            }
            MouseArea { anchors.fill: parent }
        }
    }

    Column {
        x: 13
        y: 122
        spacing: 4
        Repeater {
            model: options.display ? ["Show icons on the desktop", "Use solid teal instead of the saved wallpaper"] : ["Show Quick Launch", "Show clock"]
            Item {
                id: check
                required property string modelData
                required property int index
                width: 330
                height: 18
                activeFocusOnTab: true
                function toggle() {
                    if (index)
                        options.second = !options.second;
                    else
                        options.first = !options.first;
                }
                Keys.onSpacePressed: toggle()
                Bevel {
                    y: 2
                    width: 14
                    height: 14
                    face: "white"
                    sunken: true
                    ClassicText { anchors.centerIn: parent; text: (check.index ? options.second : options.first) ? "✓" : "" }
                }
                ClassicText { x: 20; height: parent.height; text: check.modelData; font.underline: check.activeFocus }
                MouseArea { anchors.fill: parent; onClicked: check.toggle() }
            }
        }
        Row {
            spacing: 6
            ClassicButton {
                text: options.display ? "Background..." : "Notifications..."
                width: 114
                onClicked: Panels.settings(options.display ? "personalization" : "notifications")
            }
            ClassicButton {
                visible: options.display
                text: "Settings..."
                width: 94
                onClicked: Panels.settings("display")
            }
        }
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 10
        spacing: 6
        ClassicButton {
            text: "OK"
            strong: true
            onClicked: {
                options.save();
                Panels.close();
            }
        }
        ClassicButton { text: "Cancel"; onClicked: Panels.close() }
        ClassicButton { text: "Apply"; onClicked: options.save() }
    }
}
