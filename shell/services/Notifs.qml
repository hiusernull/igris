pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.services

Singleton {
    id: root

    readonly property var history: server.trackedNotifications.values
    property list<Notification> popups: []
    property int unread: 0

    function hide(notification) {
        popups = popups.filter(n => n !== notification);
    }

    function clear() {
        for (const n of history.slice())
            n.dismiss();
        popups = [];
        unread = 0;
    }

    NotificationServer {
        id: server

        keepOnReload: true
        actionsSupported: true
        inlineReplySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: notification => {
            notification.tracked = true;
            if (!notification.transient && Panels.open !== "dashboard")
                root.unread++;
            notification.closed.connect(() => root.hide(notification));
            if (!Settings.dnd || notification.urgency === NotificationUrgency.Critical)
                root.popups = [notification, ...root.popups].slice(0, 4);
            const all = server.trackedNotifications.values;
            if (all.length > 50)
                all[0].dismiss();
        }
    }

    IpcHandler {
        target: "notifications"

        function clear(): void {
            root.clear();
        }

        function dnd(): void {
            Settings.dnd = !Settings.dnd;
        }
    }
}
