import QtQuick
import Quickshell
import Quickshell.Widgets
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
            text: Theme.fluent || Theme.mac || Theme.plasma || Theme.gnome ? "Notifications" : Notifs.history.length > 0 ? Notifs.history.length + " notifications" : "No notifications"
            font.weight: Font.DemiBold
        }

        Button {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: Notifs.history.length > 0
            icon: Theme.fluent ? "" : "clear_all"
            text: Theme.fluent ? "Clear all" : "Clear"
            onClicked: Notifs.clear()
        }
    }

    Label {
        visible: (Theme.fluent || Theme.mac) && Notifs.history.length === 0
        anchors.centerIn: parent
        anchors.verticalCenterOffset: heading.height / 2
        text: "No new notifications"
        color: Theme.c.onSurfaceVariant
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
        model: Theme.fluent ? [] : Notifs.history.slice().reverse()

        delegate: Card {
            required property var modelData

            width: ListView.view.width
            notification: modelData
        }
    }

    ListView {
        visible: Theme.fluent
        anchors.top: heading.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Theme.size.pad
        spacing: 12
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: {
            if (!Theme.fluent)
                return [];
            const groups = [];
            for (const n of Notifs.history.slice().reverse()) {
                const name = n.appName || "Notifications";
                let group = groups.find(g => g.name === name);
                if (!group) {
                    group = {
                        name,
                        first: n,
                        list: []
                    };
                    groups.push(group);
                }
                group.list.push(n);
            }
            return groups;
        }

        delegate: Column {
            id: group

            required property var modelData

            width: ListView.view.width
            spacing: 4

            Item {
                width: parent.width
                height: 32

                IconImage {
                    id: mark

                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    implicitSize: 16
                    asynchronous: true
                    source: Notifs.icon(group.modelData.first)
                }

                Label {
                    anchors.left: mark.right
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: group.modelData.name
                    font.weight: Font.DemiBold
                }

                Button {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "close"
                    iconSize: 14
                    implicitWidth: 28
                    implicitHeight: 24
                    onClicked: {
                        for (const n of group.modelData.list)
                            n.dismiss();
                    }
                }
            }

            Repeater {
                model: group.modelData.list

                Card {
                    required property var modelData

                    width: group.width
                    notification: modelData
                    grouped: true
                }
            }
        }
    }
}
