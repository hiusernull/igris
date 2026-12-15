import QtQuick
import qs.theme
import qs.components

Rectangle {
    id: root

    default property alias scene: screen.data
    property string title
    property string detail
    property bool chosen: false

    signal picked

    activeFocusOnTab: true
    Accessible.role: Accessible.RadioButton
    Accessible.name: title
    Accessible.description: detail
    Accessible.checked: chosen
    Accessible.onPressAction: picked()
    Keys.onReturnPressed: picked()
    Keys.onEnterPressed: picked()
    Keys.onSpacePressed: picked()
    width: 260
    height: 210
    radius: 10
    color: area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.07) : Theme.alpha(Theme.c.onSurface, 0.04)
    border.width: activeFocus ? 3 : chosen ? 2 : 1
    border.color: activeFocus || chosen ? Theme.c.primary : Theme.alpha(Theme.c.outlineVariant, 0.6)

    Rectangle {
        id: screen

        x: 12
        y: 12
        width: parent.width - 24
        height: 130
        radius: 6
        clip: true
        gradient: Gradient {
            GradientStop {
                position: 0
                color: Theme.alpha(Theme.c.primary, 0.35)
            }
            GradientStop {
                position: 1
                color: Theme.alpha(Theme.c.tertiary, 0.25)
            }
        }
    }

    Row {
        x: 14
        anchors.top: screen.bottom
        anchors.topMargin: 12
        spacing: 8

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: root.chosen ? "radio_button_checked" : "radio_button_unchecked"
            size: 20
            color: root.chosen ? Theme.c.primary : Theme.c.onSurfaceVariant
        }

        Column {
            width: root.width - 56
            Label {
                text: root.title
                font.weight: Font.DemiBold
            }

            Label {
                width: parent.width
                maximumLineCount: 2
                wrapMode: Text.WordWrap
                text: root.detail
                font.pixelSize: Theme.font.small
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.picked()
    }
}
