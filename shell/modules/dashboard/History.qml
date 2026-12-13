import QtQuick
import qs.theme
import qs.components
import qs.services
import qs.modules.notifications

Island {
    id: root

    color: Theme.c.surfaceContainer

    Item {
        id: heading

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.size.pad
        height: 28

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Notifs.history.length > 0 ? Notifs.history.length + " notifications" : "No notifications"
            font.weight: Font.DemiBold
        }

        Button {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.history.length > 0
            icon: "clear_all"
            text: "Clear"
            onClicked: Notifs.clear()
        }
    }

    ListView {
        anchors.top: heading.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.size.pad
        spacing: Theme.size.gap
        clip: true
        reuseItems: true
        boundsBehavior: Flickable.StopAtBounds
        model: Notifs.history.slice().reverse()

        delegate: Card {
            required property var modelData

            width: ListView.view.width
            notification: modelData
        }
    }
}
