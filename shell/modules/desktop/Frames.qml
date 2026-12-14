import QtQuick
import Quickshell
import Quickshell.I3
import qs.theme
import qs.services

Scope {
    readonly property bool on: Settings.accentFrames && Theme.fluent
    readonly property string line: on ? `client.focused ${Theme.c.primary} ${Theme.c.primary} ${Theme.c.onPrimary} ${Theme.c.primary} ${Theme.c.primary}` : `client.focused ${Theme.c.outline} ${Theme.c.surfaceContainerHighest} ${Theme.c.onSurface} ${Theme.c.primary} ${Theme.c.outline}`

    property bool touched: false

    onLineChanged: apply()
    Component.onCompleted: apply()

    function apply() {
        if (!on && !touched)
            return;
        touched = true;
        I3.dispatch(line);
    }
}
