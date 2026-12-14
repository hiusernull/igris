import QtQuick
import Quickshell
import qs.theme

Scope {
    Binding { target: Theme; property: "liquid"; value: Mac.liquid }
    Menu {}
    SystemSettings {}
    Spotlight {}
    ControlCenter {}
    LiquidCenter {}
}
