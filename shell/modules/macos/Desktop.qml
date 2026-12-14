import QtQuick
import qs.components
import qs.services
import qs.theme

Column {
    id: root

    spacing: 7
    readonly property var apps: Search.apps.filter(a => !Mac.favorites.includes(a.id)).sort((a, b) => a.name.localeCompare(b.name))

    function move(index, by) {
        const items = Array.from(Mac.favorites);
        items.splice(index + by, 0, items.splice(index, 1)[0]);
        Mac.favorites = items;
    }

    Entry {
        width: parent.width
        card: true
        title: "Show Dock"
        icon: "dock"
        interactive: false
        Switch { checked: Mac.showDock; onToggled: value => Mac.showDock = value }
    }

    Entry {
        width: parent.width
        card: true
        title: "Magnification"
        icon: "zoom_in"
        detail: "Enlarge icons when the pointer moves over them."
        interactive: false
        Switch { checked: Mac.magnify; onToggled: value => Mac.magnify = value }
    }

    Label { text: "Mission Control"; topPadding: 10; font.weight: Font.DemiBold }
    Entry {
        width: parent.width
        card: true
        title: "Show all windows"
        detail: "Control + Up Arrow or Super + Tab"
        icon: "splitscreen"
        onClicked: Panels.toggle("taskview")
        Icon { name: "open_in_new"; size: 16 }
    }

    Entry {
        width: parent.width
        card: true
        title: "App switcher"
        detail: "Alt + Tab"
        icon: "window"
        interactive: false
        Choice {
            options: ["All spaces", "Current space"]
            current: Settings.switcherAll ? 0 : 1
            onPicked: index => Settings.switcherAll = index === 0
        }
    }

    Label { text: "Pinned applications"; topPadding: 10; font.weight: Font.DemiBold }
    Entry {
        width: parent.width
        card: true
        icon: "add_circle"
        title: "Add to Dock"
        interactive: false
        Choice {
            options: root.apps.map(a => a.name)
            enabled: options.length > 0
            placeholder: enabled ? "Choose an app" : "No more apps"
            onPicked: index => Mac.favorites = [...Mac.favorites, root.apps[index].id]
        }
    }

    Repeater {
        model: Array.from(Mac.favorites)
        Entry {
            id: favorite
            required property string modelData
            required property int index
            readonly property var app: Search.apps.find(a => a.id === modelData)
            width: root.width
            card: true
            title: app?.name ?? modelData
            detail: app ? "" : "Unavailable"
            interactive: false
            Button {
                icon: "keyboard_arrow_up"
                enabled: favorite.index > 0
                opacity: enabled ? 1 : 0.3
                onClicked: root.move(favorite.index, -1)
            }
            Button {
                icon: "keyboard_arrow_down"
                enabled: favorite.index + 1 < Mac.favorites.length
                opacity: enabled ? 1 : 0.3
                onClicked: root.move(favorite.index, 1)
            }
            Button {
                icon: "remove_circle"
                onClicked: Mac.favorites = Mac.favorites.filter(id => id !== favorite.modelData)
            }
        }
    }
}
