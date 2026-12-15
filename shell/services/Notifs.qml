pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.theme
import qs.services

Singleton {
    id: root

    readonly property var history: server.trackedNotifications.values
    readonly property var badges: {
        const out = {};
        for (const n of history) {
            const entry = DesktopEntries.heuristicLookup(n?.desktopEntry || n?.appName || "");
            if (entry)
                out[entry.id] = (out[entry.id] ?? 0) + 1;
        }
        return out;
    }
    property list<Notification> popups: []
    property int unread: 0

    Connections {
        target: Panels

        function onOpenChanged() {
            if (Panels.open === "center" || Panels.open === "dashboard")
                root.popups = [];
        }
    }

    function icon(n) {
        const name = n?.appIcon ?? "";
        const found = name === "" ? "" : name.startsWith("/") || name.includes("://") ? name : Quickshell.iconPath(name, true);
        if (found !== "")
            return found;
        if (String(n?.image ?? "").startsWith("image://icon/"))
            return n.image;
        const entry = DesktopEntries.heuristicLookup(n?.desktopEntry || n?.appName || "");
        return entry ? Quickshell.iconPath(entry.icon, true) : "";
    }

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
            const app = notification.appName || "";
            if (app && !Settings.senders.includes(app))
                Settings.senders = Settings.senders.concat([app]).slice(-40);
            if (Settings.muted.includes(app)) {
                notification.dismiss();
                return;
            }
            notification.tracked = true;
            if (!notification.transient && Panels.open !== "center" && (Theme.hypr || Panels.open !== "dashboard"))
                root.unread++;
            notification.closed.connect(() => root.hide(notification));
            if (!Settings.dnd || notification.urgency === NotificationUrgency.Critical) {
                root.popups = [notification, ...root.popups].slice(0, 4);
                if (Settings.sounds && (Theme.fluent || Theme.mac) && !notification.hints["suppress-sound"])
                    Quickshell.execDetached(["pw-play", "/usr/share/sounds/freedesktop/stereo/" + (notification.urgency === NotificationUrgency.Critical ? "dialog-warning.oga" : "message-new-instant.oga")]);
            }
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
