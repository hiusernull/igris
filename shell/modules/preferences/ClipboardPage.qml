import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.fluent ? 3 : 6

    Entry {
        width: root.width
        card: true
        icon: "content_paste"
        title: "Clipboard history"
        detail: "Keep copied items to paste later with Super + V"
        interactive: false

        Switch {
            checked: Clips.history
            onToggled: value => Clips.record(value)
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "delete_sweep"
        title: "Clear clipboard data"
        detail: Clips.pins.length ? "Clears everything except pinned items" : "Clears everything copied so far"
        interactive: false

        Button {
            text: "Clear"
            onClicked: Clips.wipe()
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "keep"
        title: "Pinned items"
        detail: Clips.pins.length ? Clips.pins.length + (Clips.pins.length === 1 ? " item stays" : " items stay") + " in the history after it is cleared" : "Pin items in the clipboard history to keep them"
        onClicked: Panels.toggle("clipboard")

        Icon {
            name: "open_in_new"
            size: 16
        }
    }
}
