import QtQuick
import qs.services

FocusScope {
    id: dialog
    property string title: ""
    property string icon: ""
    property int frameWidth: 390
    property int frameHeight: 165
    property bool lower: false
    property bool alignRight: false
    default property alias contents: body.data

    focus: true
    property var dismiss: () => Panels.close()
    Keys.onEscapePressed: dismiss()

    Bevel {
        id: frame
        width: Math.min(dialog.width, dialog.frameWidth)
        height: Math.min(dialog.height, dialog.frameHeight)
        x: dialog.lower ? dialog.alignRight ? parent.width - width - 3 : 3 : Math.round((parent.width - width) / 2)
        y: dialog.lower ? parent.height - height - 3 : Math.round((parent.height - height) / 2)

        MouseArea { anchors.fill: parent }

        Rectangle {
            x: 3
            y: 3
            width: parent.width - 6
            height: 18
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: "#0a246a" }
                GradientStop { position: 1; color: "#a6caf0" }
            }
            MouseArea {
                anchors.fill: parent
                drag.target: frame
                drag.minimumX: 0
                drag.maximumX: dialog.width - frame.width
                drag.minimumY: 0
                drag.maximumY: dialog.height - frame.height
            }
            ClassicIcon { x: 2; y: 1; icon: dialog.icon }
            ClassicText {
                x: dialog.icon ? 21 : 3
                height: parent.height
                text: dialog.title
                color: "white"
                font.bold: true
            }
            ClassicButton {
                anchors.right: parent.right
                anchors.rightMargin: 2
                y: 2
                width: 16
                height: 14
                text: "×"
                activeFocusOnTab: false
                onClicked: Panels.close()
            }
        }

        FocusScope {
            id: body
            x: 3
            y: 22
            width: parent.width - 6
            height: parent.height - y - 3
            focus: true
        }
    }
}
