import QtQuick
import qs.components
import qs.modules.notifications
import qs.services
import qs.theme

FocusScope {
    id: root

    property bool folded: height > 0 && height < 500 && Notifs.history.length > 0

    implicitHeight: 606
    focus: true
    Component.onCompleted: Notifs.unread = 0

    Connections {
        target: Notifs
        function onUnreadChanged() {
            if (Notifs.unread && Panels.open === "center")
                Notifs.unread = 0;
        }
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Home) {
            folded = false;
            calendar.reset();
        } else if (!folded && (event.key === Qt.Key_Left || event.key === Qt.Key_Right))
            calendar.select(event.key === Qt.Key_Left ? -1 : 1);
        else if (!folded && (event.key === Qt.Key_Up || event.key === Qt.Key_Down))
            calendar.select(event.key === Qt.Key_Up ? -7 : 7);
        else if (!folded && (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown))
            calendar.shift += event.key === Qt.Key_PageUp ? -1 : 1;
        else
            return;
        event.accepted = true;
    }

    Item {
        id: heading

        width: parent.width
        height: 32

        Button {
            id: fold
            icon: root.folded ? "chevron_right" : "keyboard_arrow_down"
            Accessible.name: root.folded ? "Show calendar" : "Hide calendar"
            onClicked: root.folded = !root.folded
        }
        Label {
            x: fold.width + 3
            width: parent.width - x - 66
            height: parent.height
            text: Qt.formatDate(calendar.selected, "dddd, MMMM d")
            font.weight: Font.DemiBold
            MouseArea {
                anchors.fill: parent
                onClicked: root.folded = !root.folded
            }
        }
        Row {
            anchors.right: parent.right

            Button {
                icon: "today"
                Accessible.name: "Today"
                onClicked: {
                    root.folded = false;
                    calendar.reset();
                }
            }
            Button {
                icon: "schedule"
                Accessible.name: "Date and time settings"
                onClicked: Panels.settings("time")
            }
        }
    }

    Calendar {
        id: calendar

        anchors.top: heading.bottom
        anchors.topMargin: 6
        width: parent.width
        height: visible ? interactive ? 274 : 212 : 0
        visible: !root.folded
        radius: 15
        border.width: Settings.contrast ? 1 : 0
    }

    Item {
        id: tools

        anchors.top: calendar.bottom
        anchors.topMargin: 8
        width: parent.width
        height: 34

        Label {
            x: 6
            width: parent.width - actions.width - 10
            height: parent.height
            text: "Notifications" + (list.count ? "  ·  " + list.count : "")
            font.weight: Font.DemiBold
        }
        Row {
            id: actions

            anchors.right: parent.right
            spacing: 4
            Button {
                active: Settings.dnd
                icon: active ? "notifications_off" : "notifications"
                Accessible.name: "Do not disturb"
                onClicked: Settings.dnd = !Settings.dnd
            }
            Button {
                icon: "settings"
                Accessible.name: "Notification settings"
                onClicked: Panels.settings("notifications")
            }
            Button {
                visible: list.count > 0
                icon: "clear_all"
                text: "Clear"
                onClicked: Notifs.clear()
            }
        }
    }

    ListView {
        id: list

        anchors.top: tools.bottom
        anchors.topMargin: 8
        anchors.bottom: parent.bottom
        width: parent.width
        spacing: 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        activeFocusOnTab: count > 0
        keyNavigationEnabled: true
        highlightMoveDuration: Theme.anim.fast
        Keys.onDeletePressed: event => {
            if (!event.isAutoRepeat && currentItem)
                currentItem.notification.dismiss();
        }
        Keys.onPressed: event => {
            if (!currentItem || (event.key !== Qt.Key_Return && event.key !== Qt.Key_Enter))
                return;
            const action = currentItem.notification.actions.find(a => a.identifier === "default");
            if (action)
                action.invoke();
            event.accepted = true;
        }
        model: Notifs.history.slice().reverse()
        delegate: Card {
            required property var modelData

            notification: modelData
            width: ListView.view.width
            border.width: ListView.isCurrentItem && list.activeFocus ? 2 : 0
            border.color: Theme.c.primary
            onExpired: modelData.dismiss()
        }

        Column {
            visible: !list.count
            anchors.centerIn: parent
            spacing: 7
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: list.height > 66
                name: Settings.dnd ? "notifications_off" : "notifications"
                size: 30
                color: Theme.c.primary
            }
            Label {
                text: Settings.dnd ? "Do not disturb is on" : "No notifications"
                color: Theme.c.onSurfaceVariant
            }
        }
    }
}
