import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.theme
import qs.services

Scope {
    id: root

    required property string name
    property Component content
    property int keyboard: WlrKeyboardFocus.Exclusive
    property bool dim: false
    property bool when: true
    readonly property bool open: Panels.open === name && when
    // A translucent fade leaves the compositor blur visible after the menu text.
    readonly property bool menu: ["launcher", "apps", "runner", "group", "winx", "winmenu", "jump", "tray", "traymenu"].includes(name)
    property bool loaded: false

    Component.onCompleted: if (open) loaded = true
    onOpenChanged: {
        if (open) {
            unload.stop();
            loaded = true;
        } else {
            unload.restart();
        }
    }

    Timer {
        id: unload

        interval: Theme.anim.slow
        onTriggered: {
            root.loaded = false;
            Qt.callLater(gc);
        }
    }

    LazyLoader {
        active: root.loaded

        PanelWindow {
            visible: !root.menu || root.open
            screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-" + root.name
            readonly property bool browsing: root.name === "run" && Panels.browsing
            WlrLayershell.keyboardFocus: root.open && !browsing ? root.keyboard : WlrKeyboardFocus.None
            mask: !root.open || browsing ? inactive : (Theme.fluent || Theme.luna || Theme.gnome || Theme.plasma || Theme.hypr) && !root.dim ? workspace : null

            Region { id: inactive }

            Region {
                id: workspace

                y: Theme.bottom ? 0 : Theme.size.bar
                width: stage.parent.width
                height: Math.max(0, stage.parent.height - Theme.size.bar)
            }

            Rectangle {
                anchors.fill: parent
                color: Theme.c.scrim
                opacity: root.dim && root.open && stage.shown ? 0.45 : 0

                Behavior on opacity {
                    enabled: !root.menu
                    NumberAnimation {
                        duration: Theme.anim.normal
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.close()
            }

            FocusScope {
                id: stage

                property bool shown: false

                anchors.fill: parent
                anchors.margins: Theme.size.gap
                anchors.topMargin: Theme.bottom ? Theme.size.gap : Theme.size.bar + Theme.size.gap * (Theme.fluent || Theme.gnome || Theme.plasma || Theme.hypr ? 1 : 2)
                anchors.bottomMargin: Theme.bottom ? Theme.size.bar + Theme.size.gap * (Theme.fluent || Theme.gnome || Theme.plasma || Theme.hypr ? 1 : 2) : Theme.size.gap
                focus: true
                opacity: (root.menu || shown) && root.open ? 1 : 0
                transform: Translate {
                    y: root.menu || (stage.shown && root.open) ? 0 : Theme.bottom ? 14 : -14

                    Behavior on y {
                        enabled: !root.menu
                        NumberAnimation {
                            duration: Theme.anim.normal
                            easing.type: Easing.OutCubic
                        }
                    }
                }
                Component.onCompleted: shown = true
                Keys.onEscapePressed: Panels.close()

                Behavior on opacity {
                    enabled: !root.menu
                    NumberAnimation {
                        duration: Theme.anim.normal
                        easing.type: Easing.OutCubic
                    }
                }

                Loader {
                    anchors.fill: parent
                    focus: true
                    sourceComponent: root.content
                }
            }
        }
    }
}
