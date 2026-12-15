import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.services
import qs.theme
import "../../lib/captions.js" as Captions

Scope {
    id: root

    readonly property bool enabled: !Panels.locked && !Panels.open && Settings.windowButtons
    readonly property var buttons: enabled ? Captions.visible(Windows.list) : []
    readonly property bool motion: Settings.animations && !Settings.gameMode
    property var previous: null

    function setMotion() {
        Quickshell.execDetached(["igris", "window", "animations", motion ? "on" : "off"]);
    }

    Component.onCompleted: {
        ++Windows.users;
        setMotion();
    }
    Component.onDestruction: --Windows.users
    onMotionChanged: setMotion()

    Connections {
        target: Windows

        function onListChanged() {
            const before = root.previous;
            root.previous = Windows.list;
            if (!before || !root.motion || Panels.locked)
                return;
            const change = Captions.transition(before, Windows.list);
            if (change)
                flight.play(change.window, change.down);
        }
    }

    // Leave client toolbars and tabs alone. On a frameless window only the
    // small center grip accepts input until the pointer pauses over it.
    Variants {
        model: root.buttons.map(w => w.id)

        PanelWindow {
            id: strip

            required property int modelData
            readonly property var win: root.buttons.find(w => w.id === modelData)
            readonly property var output: Quickshell.screens.find(s => s.name === win?.output)
            readonly property bool edge: (win?.decoration ?? 0) < 18
            property bool expanded: false
            readonly property bool showing: !edge || expanded
            readonly property color surface: Theme.luna ? "#0054e3"
                : Theme.classic || (Theme.fluent && Settings.accentFrames) ? Theme.c.primary
                : Theme.c.surfaceContainer
            readonly property color ink: Theme.legacy ? "#ffffff"
                : win?.focused && Theme.fluent && Settings.accentFrames ? Theme.c.onPrimary
                : win?.focused ? Theme.c.onSurface : Theme.c.onSurfaceVariant
            readonly property int unit: Math.max(20, Math.min(Theme.mac ? 24 : Theme.legacy ? 27 : Theme.fluent ? 40 : 34, Math.floor(((win?.width ?? 128) - 8) / 3)))
            readonly property int left: (win?.x ?? 0) - (output?.x ?? 0) + (edge ? Math.floor(((win?.width ?? 0) - implicitWidth) / 2) : (win?.width ?? 0) - implicitWidth - 4)
            readonly property int topEdge: (win?.y ?? 0) - (output?.y ?? 0) + (edge ? 0 : 1 - (win?.decoration ?? 0))

            visible: !!win && !!output && left >= 0 && topEdge >= 0 && left + implicitWidth <= output.width && topEdge + implicitHeight <= output.height
            screen: output ?? Quickshell.screens[0]
            anchors { top: true; left: true }
            margins.left: Math.max(0, left)
            margins.top: Math.max(0, topEdge)
            implicitWidth: unit * 3
            implicitHeight: edge ? 32 : Math.max(1, (win?.decoration ?? 26) - 2)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "igris-caption"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            color: "transparent"

            mask: Region { item: targetArea }

            Item {
                id: targetArea
                anchors.horizontalCenter: parent.horizontalCenter
                width: strip.showing ? parent.width : 56
                height: strip.showing ? parent.height : 4
            }
            HoverHandler {
                id: hover
                onHoveredChanged: if (!hovered) strip.expanded = false
            }
            Timer {
                interval: 130
                running: strip.edge && hover.hovered && !strip.expanded
                onTriggered: strip.expanded = true
            }

            Rectangle {
                visible: !strip.showing
                anchors.horizontalCenter: parent.horizontalCenter
                width: 30
                height: 3
                radius: Theme.classic ? 0 : 2
                color: Theme.c.primary
                border.color: Theme.alpha(Theme.c.onPrimary, 0.45)
            }
            Rectangle {
                visible: strip.edge && strip.expanded
                anchors.fill: parent
                color: strip.surface
                border.color: Theme.stroke
                bottomLeftRadius: Theme.size.radius
                bottomRightRadius: Theme.size.radius
            }

            Row {
                visible: strip.showing
                Repeater {
                    model: Theme.mac ? ["Close", "Minimize", "Maximize"] : ["Minimize", "Maximize", "Close"]

                    Rectangle {
                        id: button

                        required property string modelData
                        readonly property bool closeButton: modelData === "Close"
                        readonly property bool maximize: modelData === "Maximize"
                        readonly property bool restore: maximize && !!strip.win?.maximized
                        readonly property color ink: Theme.mac || Theme.classic ? "#171717"
                            : closeButton && hit.containsMouse ? "white" : strip.ink
                        width: strip.unit
                        height: strip.implicitHeight
                        color: "transparent"

                        Rectangle {
                            anchors.centerIn: parent
                            height: Theme.mac ? 14 : Theme.legacy ? Math.min(parent.height - 2, 21)
                                : Theme.fluent ? parent.height - 2 : Math.min(parent.height - 2, 26)
                            width: Theme.fluent ? parent.width - 2 : height
                            radius: Theme.mac || Theme.gnome || Theme.plasma ? height / 2 : Theme.size.control
                            border.width: Theme.legacy ? 1 : 0
                            border.color: hit.pressed ? "#404040" : "#ffffff"
                            color: Theme.mac ? (button.closeButton ? "#ff5f57" : button.maximize ? "#28c840" : "#febc2e")
                                : Theme.classic ? Theme.c.surface
                                : Theme.luna ? (button.closeButton ? "#df421d" : "#427cf4")
                                : button.closeButton && hit.containsMouse ? (hit.pressed ? "#a52317" : "#c42b1c")
                                : Theme.alpha(strip.ink, hit.pressed ? 0.16 : hit.containsMouse ? 0.11 : Theme.gnome ? 0.07 : 0)
                        }
                        Accessible.role: Accessible.Button
                        Accessible.name: restore ? "Restore size" : modelData
                        Accessible.onPressAction: activate()

                        function activate() {
                            if (!strip.win)
                                return;
                            const id = strip.modelData;
                            if (closeButton)
                                Windows.close(id);
                            else
                                Windows.control(modelData.toLowerCase(), id);
                        }

                        Item {
                            visible: !Theme.mac || hit.containsMouse
                            scale: Theme.mac ? 0.7 : 1
                            width: 10
                            height: 10
                            anchors.centerIn: parent

                            Rectangle {
                                visible: button.modelData === "Minimize"
                                anchors.verticalCenter: parent.verticalCenter
                                width: 10
                                height: 1
                                color: button.ink
                            }
                            Rectangle {
                                visible: button.restore
                                x: 2
                                width: 8
                                height: 1
                                color: button.ink

                                Rectangle { x: 7; width: 1; height: 8; color: button.ink }
                                Rectangle { width: 1; height: 2; color: button.ink }
                                Rectangle { x: 6; y: 7; width: 2; height: 1; color: button.ink }
                            }
                            Rectangle {
                                visible: button.maximize
                                y: button.restore ? 2 : 0
                                width: button.restore ? 8 : 10
                                height: width
                                color: "transparent"
                                border.color: button.ink
                            }
                            Repeater {
                                model: button.closeButton ? 2 : 0
                                Rectangle {
                                    required property int index
                                    anchors.centerIn: parent
                                    width: 13
                                    height: 1
                                    rotation: index ? 45 : -45
                                    color: button.ink
                                    antialiasing: true
                                }
                            }
                        }
                        MouseArea {
                            id: hit
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: button.activate()
                        }
                    }
                }
            }
        }
    }

    // Animate only a small, input-transparent app icon, never a screen grab.
    PanelWindow {
        id: flight

        property real progress: 0
        property real originX: 0
        property real originY: 0
        property string icon: ""
        function play(win, down) {
            const output = Quickshell.screens.find(s => s.name === win.output);
            if (!output)
                return;
            travel.stop();
            screen = output;
            originX = win.x - output.x + win.width / 2;
            originY = win.y - output.y + win.height / 2;
            icon = Windows.entry(win)?.icon || "application-x-executable";
            travel.from = down ? 0 : 1;
            travel.to = down ? 1 : 0;
            travel.start();
        }

        visible: travel.running && !Panels.locked && root.motion
        implicitWidth: 48
        implicitHeight: 48
        color: "transparent"
        anchors { top: true; left: true }
        margins.left: Math.max(0, Math.round(originX + ((screen?.width ?? 0) / 2 - originX) * progress - 24))
        margins.top: Math.max(0, Math.round(originY + ((Theme.bottom || Theme.mac ? (screen?.height ?? 0) - 26 : 26) - originY) * progress - 24))
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "igris-window-motion"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        mask: Region {}

        IconImage {
            anchors.centerIn: parent
            implicitSize: 42
            source: flight.icon ? Quickshell.iconPath(flight.icon, "application-x-executable") : ""
            scale: 1 - flight.progress * 0.55
            opacity: 1 - Math.pow(Math.abs(2 * flight.progress - 1), 3)
        }
        NumberAnimation {
            id: travel
            target: flight
            property: "progress"
            duration: 185
            easing.type: Easing.InOutCubic
        }
    }
}
