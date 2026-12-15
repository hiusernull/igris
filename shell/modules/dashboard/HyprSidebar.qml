import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Overlay {
    name: Panels.open === "center" ? "center" : "dashboard"
    when: Theme.hypr

    content: FocusScope {
        id: root

        property bool center: false
        readonly property int inset: height < 660 ? 12 : 16
        readonly property int span: Math.min(width, Math.max(388, Theme.font.body * 27))
        property bool collapsed: false
        property var hintSource: null

        Binding {
            target: root
            property: "center"
            when: Panels.open === "center" || Panels.open === "dashboard"
            value: Panels.open === "center"
            restoreMode: Binding.RestoreNone
        }

        function expand(name) {
            collapsed = false;
            Panels.open = name;
        }

        function switchPage() {
            collapsed = false;
            Panels.toggle(center ? "dashboard" : "center");
        }

        function lock() {
            Panels.close();
            Panels.locked = true;
        }

        focus: true
        Keys.onPressed: event => {
            if (!(event.modifiers & Qt.ControlModifier))
                return;
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)
                switchPage();
            else if (event.key === Qt.Key_B)
                collapsed = !collapsed;
            else
                return;
            event.accepted = true;
        }

        Connections {
            target: Panels
            function onOpenChanged() {
                if (Panels.open === "dashboard" || Panels.open === "center")
                    root.collapsed = false;
            }
        }

        component Action: Button {
            id: action

            required property string hint

            Accessible.role: Accessible.Button
            Accessible.name: hint
            Accessible.onPressAction: clicked()
            onHoveredChanged: {
                if (hovered) {
                    root.hintSource = action;
                    hintDelay.restart();
                } else if (root.hintSource === action)
                    root.hintSource = null;
            }
            implicitWidth: 36
            implicitHeight: 36
            iconSize: 19
            radius: 12
            color: active ? Theme.c.primary : hovered ? Theme.c.surfaceContainerHighest : Theme.c.surfaceContainer
        }

        Panel {
            id: panel

            anchors.right: parent.right
            width: root.collapsed ? 56 : root.span
            height: Math.min(parent.height, root.collapsed ? rail.implicitHeight + 20 : page.item ? page.item.implicitHeight + page.y + footer.height + 2 * root.inset : 620)
            radius: 21
            color: Theme.alpha(Theme.c.surfaceContainerLow, Settings.contrast || !Settings.transparency ? 1 : Math.max(0.88, Settings.opacity / 100))
            border.color: Theme.alpha(Theme.c.primary, Settings.contrast ? 1 : 0.35)

            Column {
                id: rail

                visible: root.collapsed
                x: 10
                y: 10
                spacing: 6
                Action { hint: "Expand sidebar"; icon: "chevron_left"; onClicked: root.collapsed = false }
                Action { hint: "Quick controls"; icon: "tune"; onClicked: root.expand("dashboard") }
                Action { hint: "Notifications"; icon: Settings.dnd ? "notifications_off" : "notifications"; onClicked: root.expand("center") }
                Action { hint: "Sound"; icon: Audio.icon; onClicked: Panels.toggle("audio"); onScrolled: delta => Audio.step(delta * 0.05) }
                Action { hint: "Screenshot"; icon: "screenshot_region"; onClicked: Panels.toggle("capture") }
                Action { hint: "Settings"; icon: "settings"; onClicked: Panels.toggle("preferences") }
                Action { hint: "Lock"; icon: "lock"; onClicked: root.lock() }
                Action { hint: "Session"; icon: "power_settings_new"; onClicked: Panels.toggle("session") }
                Action { hint: "Close"; icon: "close"; onClicked: Panels.close() }
            }

            Item {
                id: header

                visible: !root.collapsed
                x: root.inset
                y: x
                width: root.span - x * 2
                height: Math.max(44, Theme.font.title + Theme.font.body + 14)

                SystemClock {
                    id: clock
                    precision: SystemClock.Minutes
                    enabled: header.visible
                }

                Column {
                    x: 4
                    width: parent.width - tabs.width - 14
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        width: parent.width
                        text: Qt.formatDateTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                        color: Theme.c.primary
                        font.family: Theme.font.mono
                        font.pixelSize: Theme.font.title + 8
                        font.weight: Font.Bold
                    }
                    Label {
                        width: parent.width
                        text: Qt.formatDate(clock.date, "ddd") + "  ·  " + Qt.formatDate(clock.date, Settings.dateFormat)
                        color: Theme.c.onSurfaceVariant
                        font.pixelSize: Theme.font.small + 1
                    }
                }

                Row {
                    id: tabs
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5

                    Action {
                        hint: "Quick controls"
                        icon: "tune"
                        active: !root.center
                        onClicked: if (root.center) root.switchPage()
                    }
                    Action {
                        hint: "Notifications and calendar"
                        icon: Settings.dnd ? "notifications_off" : "notifications"
                        active: root.center
                        onClicked: if (!root.center) root.switchPage()

                        Rectangle {
                            visible: !root.center && Notifs.unread > 0
                            x: parent.width - 11
                            y: 3
                            width: 8
                            height: 8
                            radius: 4
                            color: Theme.c.primary
                        }
                    }
                    Action { hint: "Collapse sidebar"; icon: "chevron_right"; onClicked: root.collapsed = true }
                    Action { hint: "Close"; icon: "close"; onClicked: Panels.close() }
                }
            }

            Loader {
                id: page

                x: root.inset
                y: header.y + header.height + root.inset
                width: header.width
                height: Math.max(0, footer.y - root.inset - y)
                active: !root.collapsed
                focus: active
                sourceComponent: root.center ? agenda : controls
            }

            Row {
                id: footer

                visible: !root.collapsed
                x: root.inset
                width: header.width
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.inset
                spacing: Math.max(0, (width - 7 * 36) / 6)

                Action { hint: "Wallpaper"; icon: "wallpaper"; onClicked: Panels.toggle("walls") }
                Action { hint: "Clipboard"; icon: "content_paste"; onClicked: Panels.toggle("clipboard") }
                Action { hint: "Screenshot"; icon: "screenshot_region"; onClicked: Panels.toggle("capture") }
                Action { hint: "Keyboard shortcuts"; icon: "keyboard"; onClicked: Panels.toggle("keys") }
                Action { hint: "Settings"; icon: "settings"; onClicked: Panels.toggle("preferences") }
                Action { hint: "Lock"; icon: "lock"; onClicked: root.lock() }
                Action { hint: "Session"; icon: "power_settings_new"; onClicked: Panels.toggle("session") }
            }
        }

        Timer {
            id: hintDelay
            interval: 450
        }

        Rectangle {
            visible: !!root.hintSource?.visible && !hintDelay.running
            anchors.right: panel.left
            anchors.rightMargin: 8
            y: visible ? root.hintSource.mapToItem(root, 0, (root.hintSource.height - height) / 2).y : 0
            width: caption.implicitWidth + 20
            height: caption.implicitHeight + 14
            radius: 10
            color: Theme.c.surfaceContainer
            border.color: Theme.c.outlineVariant
            Label {
                id: caption
                anchors.centerIn: parent
                text: root.hintSource?.hint || ""
                font.pixelSize: Theme.font.small + 1
            }
        }

        Component { id: controls; HyprControls {} }
        Component { id: agenda; HyprAgenda {} }
    }
}
