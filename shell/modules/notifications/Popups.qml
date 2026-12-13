import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.theme
import qs.services

LazyLoader {
    active: Notifs.popups.length > 0

    PanelWindow {
        screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
        anchors {
            top: !Theme.bottom
            bottom: Theme.bottom
            right: true
        }
        margins.top: Theme.size.gap
        margins.bottom: Theme.size.gap
        margins.right: Theme.size.gap
        implicitWidth: Theme.fluent ? 364 : 380
        implicitHeight: stack.implicitHeight
        color: "transparent"
        exclusionMode: ExclusionMode.Normal
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "igris-notifications"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Column {
            id: stack

            width: parent.width
            spacing: Theme.size.gap

            Repeater {
                model: Notifs.popups

                Card {
                    id: card

                    required property var modelData

                    width: stack.width
                    notification: modelData
                    popup: true
                    onExpired: Notifs.hide(modelData)
                    opacity: 0
                    x: 40
                    Component.onCompleted: {
                        opacity = 1;
                        x = 0;
                    }

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Theme.anim.normal
                        }
                    }

                    Behavior on x {
                        NumberAnimation {
                            duration: Theme.anim.normal
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }
}
