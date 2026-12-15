import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme
import "../../lib/favorites.js" as Favorites

Column {
    id: root
    required property bool launcher
    readonly property var favorites: Theme.plasma ? Settings.kdeFavorites : Settings.gnomeFavorites
    readonly property var apps: Search.apps.concat(Search.builtin)
    readonly property var entries: favorites.map(id => apps.find(app => app.id === id)).filter(Boolean)
    spacing: 6

    Entry {
        visible: Theme.hypr && !root.launcher
        width: parent.width
        card: true
        title: "Active window title"
        icon: "window"
        onClicked: Settings.hyprTitle = !Settings.hyprTitle
        Switch {
            checked: Settings.hyprTitle
            onToggled: value => Settings.hyprTitle = value
        }
    }

    Entry {
        visible: Theme.hypr && !root.launcher
        width: parent.width
        card: true
        title: "Media controls"
        detail: "Show the current track when there is room"
        icon: "music_note"
        onClicked: Settings.hyprMedia = !Settings.hyprMedia
        Switch {
            checked: Settings.hyprMedia
            onToggled: value => Settings.hyprMedia = value
        }
    }

    Repeater {
        model: Theme.hypr && root.launcher ? [
            ["Apps", "search", "", "Super+Space"],
            ["Actions", "tune", ":", "Search desktop actions"],
            ["Run", "terminal", ">", "Run a command or open a path"],
            ["Web", "public", "?", "Search the web"],
            ["Emoji", "mood", ".", "Copy a character"]
        ] : []
        Entry {
            required property var modelData
            width: root.width
            card: true
            title: modelData[0]
            icon: modelData[1]
            detail: modelData[3]
            onClicked: Panels.search(modelData[2])
            Label { text: modelData[2] }
        }
    }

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
        visible: root.launcher && !Theme.hypr
        width: parent.width
        card: true
        icon: "apps"
        title: Theme.gnome ? "Show Applications" : "Open Application Launcher"
        detail: Theme.gnome ? "Right-click an app to add it to the dash" : "Use Ctrl+D for favorites and Ctrl+P for panel pins"
        onClicked: Panels.toggle(Theme.gnome ? "apps" : "launcher")
        Icon { name: "chevron_right" }
    }
    Repeater {
        model: root.launcher && !Theme.hypr ? root.entries : []
        Entry {
            required property var modelData
            required property int index

            function changeFavorite(offset) {
                const id = modelData.id;
                const values = offset
                    ? Favorites.swap(root.favorites, id, root.entries[index + offset]?.id)
                    : root.favorites.filter(value => value !== id);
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
