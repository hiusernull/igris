import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.services

Variants {
    model: Quickshell.screens

    Scope {
        id: output
        required property ShellScreen modelData
        readonly property real shade: modelData ? Brightness.shade(modelData.name) : 0

        LazyLoader {
            active: output.shade > 0
            PanelWindow {
                screen: output.modelData
                color: Qt.rgba(0, 0, 0, output.shade)
                anchors { top: true; left: true; right: true; bottom: true }
                exclusionMode: ExclusionMode.Ignore
                WlrLayershell.layer: WlrLayer.Overlay
                WlrLayershell.namespace: "igris-dimmer"
                WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
                mask: Region {}
            }
        }
    }
}
