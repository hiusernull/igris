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

    // Only the button strip receives input. Sway still owns the draggable
    // title, borders, focus, and double-click behavior of the window.
    Variants {
        model: root.buttons.map(w => w.id)

        PanelWindow {
            id: strip

            required property int modelData
            readonly property var win: root.buttons.find(w => w.id === modelData)
            readonly property var output: Quickshell.screens.find(s => s.name === win?.output)
            readonly property color ink: Theme.legacy ? "#ffffff"
                : win?.focused && Theme.fluent && Settings.accentFrames ? Theme.c.onPrimary
                : win?.focused ? Theme.c.onSurface : Theme.c.onSurfaceVariant
            readonly property int unit: Math.max(20, Math.min(Theme.legacy ? 27 : 40, Math.floor(((win?.width ?? 128) - 8) / 3)))
            readonly property int left: (win?.x ?? 0) + (win?.width ?? 0) - (output?.x ?? 0) - implicitWidth - 4
            readonly property int topEdge: (win?.y ?? 0) - (win?.decoration ?? 0) - (output?.y ?? 0) + 1

            visible: !!win && !!output && left >= 0 && topEdge >= 0 && left + implicitWidth <= output.width && topEdge + implicitHeight <= output.height
            screen: output ?? Quickshell.screens[0]
            anchors { top: true; left: true }
            margins.left: Math.max(0, left)
            margins.top: Math.max(0, topEdge)
            implicitWidth: unit * 3
            implicitHeight: Math.max(1, (win?.decoration ?? 26) - 2)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "igris-caption"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            color: "transparent"

            Row {
                Repeater {
                    model: ["Minimize", "Maximize", "Close"]

                    Rectangle {
                        id: button

                        required property int index
                        required property string modelData
                        readonly property bool restore: index === 1 && !!strip.win?.maximized
                        readonly property color ink: index === 2 && hit.containsMouse ? "white" : strip.ink
                        width: strip.unit
                        height: strip.implicitHeight
                        // Let the actual Sway title color show through on every profile.
                        color: !hit.containsMouse ? "transparent"
                            : index === 2 ? (hit.pressed ? "#a52317" : "#c42b1c")
                            : Theme.alpha(strip.ink, hit.pressed ? 0.16 : 0.09)
                        Accessible.role: Accessible.Button
                        Accessible.name: restore ? "Restore size" : modelData
                        Accessible.onPressAction: activate()

                        function activate() {
                            if (!strip.win)
                                return;
                            const id = strip.modelData;
                            if (index === 2)
                                Windows.close(id);
                            else
                                Windows.control(modelData.toLowerCase(), id);
                        }

                        Item {
                            width: 10
                            height: 10
                            anchors.centerIn: parent

                            Rectangle {
                                visible: button.index === 0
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
                                visible: button.index === 1
                                y: button.restore ? 2 : 0
                                width: button.restore ? 8 : 10
                                height: width
                                color: "transparent"
                                border.color: button.ink
                            }
                            Repeater {
                                model: button.index === 2 ? 2 : 0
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
