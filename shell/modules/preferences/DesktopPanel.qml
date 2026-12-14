import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Column {
    id: root
    required property bool launcher
    readonly property var favorites: Theme.plasma ? Settings.kdeFavorites : Settings.gnomeFavorites
    readonly property var apps: Search.apps.concat(Search.builtin)
    readonly property var entries: favorites.map(id => apps.find(app => app.id === id)).filter(Boolean)
    spacing: 6

    Entry {
        visible: !root.launcher && Theme.plasma
        width: parent.width
        card: true
        title: "Panel at the bottom"
        detail: "Turn off to move the panel to the top"
        icon: "vertical_align_bottom"
        onClicked: Settings.kdeBottom = !Settings.kdeBottom
        Switch {
            checked: Settings.kdeBottom
            onToggled: value => Settings.kdeBottom = value
        }
    }

    Entry {
        visible: !root.launcher
        width: parent.width
        card: true
        title: "Show date"
        icon: "calendar_month"
        onClicked: Settings.showDate = !Settings.showDate
        Switch {
            checked: Settings.showDate
            onToggled: v => Settings.showDate = v
        }
    }
    Entry {
        visible: !root.launcher
        width: parent.width
        card: true
        title: "24-hour clock"
        icon: "schedule"
        onClicked: Settings.clock24 = !Settings.clock24
        Switch {
            checked: Settings.clock24
            onToggled: v => Settings.clock24 = v
        }
    }
    Entry {
        visible: !root.launcher
        width: parent.width
        card: true
        icon: "notifications"
        title: "Notifications"
        onClicked: Panels.settings("notifications")
        Icon { name: "chevron_right" }
    }
    Entry {
        visible: root.launcher
        width: parent.width
        card: true
        icon: "apps"
        title: Theme.gnome ? "Show Applications" : "Open Application Launcher"
        detail: Theme.gnome ? "Right-click an app to add it to the dash" : "Use Ctrl+D for favorites and Ctrl+P for panel pins"
        onClicked: Panels.toggle(Theme.gnome ? "apps" : "launcher")
        Icon { name: "chevron_right" }
    }
    Repeater {
        model: root.launcher ? root.entries : []
        Entry {
            required property var modelData
            required property int index

            function changeFavorite(offset) {
                const values = Array.from(root.favorites);
                const i = values.indexOf(modelData.id);
                if (i < 0)
                    return;
                if (!offset)
                    values.splice(i, 1);
                else {
                    const other = values.indexOf(root.entries[index + offset].id);
                    [values[i], values[other]] = [values[other], values[i]];
                }
                if (Theme.plasma)
                    Settings.kdeFavorites = values;
                else
                    Settings.gnomeFavorites = values;
            }

            width: root.width
            card: true
            interactive: false
            title: modelData.name
            Button {
                icon: "keyboard_arrow_up"
                enabled: index > 0
                opacity: enabled ? 1 : 0.35
                Accessible.name: "Move up"
                onClicked: changeFavorite(-1)
            }
            Button {
                icon: "keyboard_arrow_down"
                enabled: index + 1 < root.entries.length
                opacity: enabled ? 1 : 0.35
                Accessible.name: "Move down"
                onClicked: changeFavorite(1)
            }
            Button {
                icon: "close"
                Accessible.name: "Remove from favorites"
                onClicked: changeFavorite(0)
            }
        }
    }
}
