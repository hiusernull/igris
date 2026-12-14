import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.services
import qs.theme

Scope {
    id: shell
    readonly property date clock: minutes.date
    property var items: []
    property point spot

    function context(x, y, entries) {
        spot = Qt.point(x, y);
        items = entries;
        Panels.open = "classicContext";
    }

    Component.onCompleted: ++Windows.users
    Component.onDestruction: --Windows.users

    SystemClock { id: minutes; precision: SystemClock.Minutes }

    Variants {
        model: Quickshell.screens
        ClassicBar { controller: shell }
    }

    Variants {
        model: Quickshell.screens
        ClassicDesk { controller: shell }
    }

    function redirectSearch() {
        if (Panels.open === "launcher" && (Panels.seeking || Panels.query))
            Panels.open = "classicSearch";
    }

    Connections {
        target: Panels
        function onQueryChanged() { Qt.callLater(shell.redirectSearch); }
        function onSeekingChanged() { Qt.callLater(shell.redirectSearch); }
        function onOpenChanged() {
            if (Panels.open === "preferences") {
                if (Panels.page && Panels.page !== "home")
                    Panels.open = "properties";
                else
                    Panels.page = "";
            }
            shell.redirectSearch();
        }
    }

    LazyLoader {
        active: (Panels.open === "preferences" && !Panels.page) || ["launcher", "run", "session", "classicSearch", "classicFiles", "classicWeb", "classicOptions", "classicDisplay", "classicContext", "classicDate", "classicVolume"].includes(Panels.open)

        PanelWindow {
            screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors { top: true; left: true; right: true; bottom: true }
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "igris-classic-popup"
            WlrLayershell.layer: WlrLayer.Overlay
            readonly property bool browsing: Panels.open === "run" && Panels.browsing
            WlrLayershell.keyboardFocus: browsing ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive

            mask: browsing ? inactive : ["launcher", "classicContext"].includes(Panels.open) ? workspace : null
            Region { id: inactive }
            Region {
                id: workspace
                width: stage.width
                height: stage.height
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: Panels.close()
            }

            Loader {
                id: stage
                anchors.fill: parent
                anchors.bottomMargin: Theme.size.bar
                focus: true
                Keys.onEscapePressed: Panels.close()
                sourceComponent: {
                    switch (Panels.open) {
                    case "launcher": return launcher;
                    case "run": return runDialog;
                    case "session": return shutdown;
                    case "preferences": return controlPanel;
                    case "classicOptions":
                    case "classicDisplay": return properties;
                    case "classicVolume": return volume;
                    case "classicDate": return calendar;
                    case "classicFiles":
                    case "classicWeb":
                    case "classicSearch": return finder;
                    case "classicContext": return contextMenu;
                    default: return null;
                    }
                }
            }
            Component { id: launcher; ClassicStart {} }
            Component { id: runDialog; ClassicRun {} }
            Component { id: shutdown; ClassicShutdown {} }
            Component { id: controlPanel; ClassicPanel {} }
            Component { id: properties; ClassicOptions {} }
            Component { id: calendar; ClassicDate { today: shell.clock } }
            Component { id: volume; ClassicVolume {} }
            Component { id: finder; ClassicSearch {} }
            Component {
                id: contextMenu
                Item {
                    focus: true
                    Keys.onUpPressed: popup.picked = popup.picked < 0 ? shell.items.length - 1 : (popup.picked + shell.items.length - 1) % shell.items.length
                    Keys.onDownPressed: popup.picked = (popup.picked + 1) % shell.items.length
                    Keys.onReturnPressed: popup.activated(popup.picked)
                    Keys.onEnterPressed: popup.activated(popup.picked)

                    ClassicMenu {
                        id: popup
                        x: Math.max(0, Math.min(shell.spot.x, parent.width - width))
                        y: Math.max(0, Math.min(shell.spot.y, parent.height - height))
                        entries: shell.items
                        onHighlighted: item => picked = item
                        onActivated: item => {
                            const action = entries[item];
                            if (action) {
                                Panels.close();
                                action.run();
                            }
                        }
                    }
                }
            }
        }
    }
}
