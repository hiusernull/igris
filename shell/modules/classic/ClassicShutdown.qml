import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

ClassicDialog {
    id: session
    title: "Shut Down Windows"
    frameWidth: 389
    frameHeight: 232
    property int choice: 1
    property bool listing: false
    property int candidate: choice
    onListingChanged: candidate = choice
    function step(delta) {
        const next = ((listing ? candidate : choice) + actions.length + delta) % actions.length;
        if (listing)
            candidate = next;
        else
            choice = next;
    }
    property string error: ""
    readonly property var actions: [
        {name: "Log off " + Quickshell.env("USER"), detail: "Ends your session, leaving the computer running.", command: ["swaymsg", "exit"]},
        {name: "Shut down", detail: "Ends your session and shuts down the computer so that you can safely turn off power.", command: ["systemctl", "poweroff"]},
        {name: "Restart", detail: "Ends your session, shuts down Windows, and starts Windows again.", command: ["systemctl", "reboot"]},
        {name: "Stand by", detail: "Locks the computer and puts it in a low-power state.", command: ["systemctl", "suspend"]},
        {name: "Lock Computer", detail: "Keeps your programs running while you are away."}
    ]
    function confirm() {
        if (process.running)
            return;
        if (listing) {
            choice = candidate;
            listing = false;
            return;
        }
        if (choice === 4) {
            Panels.close();
            Panels.locked = true;
            return;
        }
        if (choice === 3) {
            Panels.locked = true;
            Quickshell.execDetached(actions[choice].command);
            Panels.close();
            return;
        }
        process.command = actions[choice].command;
        process.running = true;
    }
    Keys.onDownPressed: step(1)
    Keys.onUpPressed: step(-1)
    Keys.onReturnPressed: event => { if (!event.isAutoRepeat) confirm(); }
    Keys.onEnterPressed: event => { if (!event.isAutoRepeat) confirm(); }
    Keys.onEscapePressed: listing ? listing = false : Panels.close()
    onChoiceChanged: error = ""

    Process {
        id: process
        onExited: status => {
            if (!status)
                Panels.close();
            else
                session.error = "This action could not be completed. Check your session permissions.";
        }
    }

    Bevel {
        width: parent.width
        height: 66
        sunken: true
        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#ffffff" }
                GradientStop { position: 1; color: "#80b8e7" }
            }
            ClassicIcon { x: 14; y: 6; size: 48; icon: "flag" }
            ClassicText { x: 68; y: 6; text: "Igris"; font.bold: true; font.pixelSize: 13 }
            ClassicText { x: 66; y: 16; text: "Windows"; font.bold: true; font.pixelSize: 27 }
            ClassicText { x: 185; y: 16; text: "2000"; font.pixelSize: 27 }
            ClassicText { x: 68; y: 44; text: "Professional"; font.bold: true; font.pixelSize: 13 }
            Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 3; color: "#0a246a" }
        }
    }
    ClassicIcon { x: 13; y: 79; size: 32; icon: "shutdown" }
    ClassicText { x: 57; y: 75; text: "What do you want the computer to do?" }

    Bevel {
        id: box
        x: 56
        y: 94
        width: parent.width - x - 23
        height: 22
        sunken: true
        face: "white"

        Rectangle {
            x: 3
            y: 3
            width: parent.width - 22
            height: 16
            color: "#0a246a"
            ClassicText { x: 2; color: "white"; text: session.actions[session.choice].name }
            MouseArea { anchors.fill: parent; onClicked: session.listing = !session.listing }
        }
        ClassicButton {
            x: parent.width - 19
            y: 2
            width: 17
            height: 18
            text: "▾"
            onClicked: session.listing = !session.listing
        }
    }

    ClassicText {
        x: box.x
        y: 125
        width: box.width
        wrapMode: Text.WordWrap
        text: session.error || session.actions[session.choice].detail
        color: session.error ? "#990000" : "black"
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 10
        spacing: 6
        ClassicButton { text: "OK"; strong: true; enabled: !process.running; onClicked: session.confirm() }
        ClassicButton { text: "Cancel"; onClicked: Panels.close() }
        ClassicButton { text: "Help"; onClicked: Panels.open = "keys" }
    }

    ClassicMenu {
        x: box.x
        y: box.y + box.height
        width: box.width
        maximum: 130
        visible: session.listing
        entries: session.actions
        picked: session.candidate
        onHighlighted: item => session.candidate = item
        onActivated: item => {
            session.choice = item;
            session.listing = false;
        }
    }
}
