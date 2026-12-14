import QtQuick
import Quickshell
import qs.theme
import qs.modules.connect as Connect
import qs.modules.wallpaper as Wallpaper

Scope {
    Binding { target: Theme; property: "liquid"; value: Mac.liquid }
    Menu {}
    SystemSettings {}
    Spotlight {}
    ControlCenter {}
    LiquidCenter {}
    Connect.Devices {}
    Wallpaper.Picker {}
}
