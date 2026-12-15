//@ pragma UseQApplication
//@ pragma Env QT_QUICK_BACKEND=software
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma IconTheme Papirus-Dark

import QtQuick
import Quickshell
import qs.theme
import qs.modules.bar
import qs.modules.luna
import qs.modules.classic
import qs.modules.desktop
import qs.modules.polkit
import qs.modules.keys
import qs.modules.wallpaper as Wallpaper
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.osd
import qs.modules.snap
import qs.modules.taskmgr
import qs.modules.taskview
import qs.modules.dashboard
import qs.modules.session
import qs.modules.lock
import qs.modules.connect as Connect
import qs.modules.preferences
import qs.modules.clipboard
import qs.modules.capture
import qs.modules.flyouts
import qs.modules.macos as MacOS
import qs.services

ShellRoot {
    readonly property var eager: [Shot, Settings, Record, Panels]

    settings.watchFiles: false

    Dimmer {}

    LazyLoader {
        active: source !== ""
        source: Theme.classic ? "modules/classic/ClassicShell.qml" : ""
    }

    Variants {
        model: Theme.layout === "taskbar" ? (Settings.taskbarAll || !Theme.fluent ? Quickshell.screens : Quickshell.screens.slice(0, 1)) : []

        Bar {}
    }

    LazyLoader {
        active: source !== ""
        source: ["dock", "gnome", "panel", "hypr"].includes(Theme.layout) ? "modules/bar/AlternateBars.qml" : ""
    }

    LazyLoader {
        active: source !== ""
        source: Theme.mac ? "modules/macos/Surfaces.qml" : ""
    }

    LazyLoader {
        active: source !== ""
        source: Theme.layout === "luna" ? "modules/luna/LunaProfile.qml" : ""
    }

    LazyLoader {
        active: Theme.fluent

        Scope {
            Assist {}
            Desktop {}
            Frames {}
        }
    }

    component Surface: LazyLoader {
        required property string panel
        required property string file
        property bool available: true
        readonly property bool requested: available && Panels.open === panel

        source: requested || linger.running ? "modules/" + file + ".qml" : ""
        active: source !== ""
        onRequestedChanged: {
            if (requested)
                linger.stop();
            else
                linger.restart();
        }

        readonly property Timer linger: Timer {
            interval: Theme.anim.slow + 30
        }
    }

    Surface { panel: "launcher"; file: "launcher/HyprLauncher"; available: Theme.hypr }
    Surface { panel: Panels.open === "center" ? "center" : "dashboard"; file: "dashboard/HyprSidebar"; available: Theme.hypr }
    Surface { panel: "launcher"; file: "launcher/Launcher"; available: Theme.fluent }
    Surface { panel: "launcher"; file: "launcher/Kickoff"; available: Theme.style === "kde" }
    Surface { panel: "apps"; file: "launcher/Grid"; available: Theme.mac }
    Surface { panel: Panels.open === "apps" ? "apps" : "launcher"; file: "launcher/Activities"; available: Theme.gnome }
    Surface { panel: "runner"; file: "launcher/Runner"; available: Theme.plasma }
    Surface { panel: "dashboard"; file: Theme.fluent ? "dashboard/Quick" : Theme.gnome ? "dashboard/GnomeQuick" : Theme.plasma ? "dashboard/PlasmaTray" : "dashboard/Dashboard"; available: !Theme.mac && !Theme.hypr }
    Surface { panel: "weather"; file: Theme.fluent ? "flyouts/Widgets" : "flyouts/Forecast" }
    Surface { panel: "winx"; file: "flyouts/Links"; available: Theme.fluent }
    Surface { panel: "project"; file: "flyouts/Project"; available: Theme.fluent }
    Surface { panel: "run"; file: "flyouts/Run"; available: Theme.fluent }
    Surface { panel: "winmenu"; file: "flyouts/WindowMenu"; available: Theme.fluent }
    Surface { panel: "traymenu"; file: "flyouts/TrayMenu"; available: Theme.fluent }
    Surface { panel: "emoji"; file: "flyouts/Picker"; available: Theme.fluent }
    Surface { panel: "session"; file: "session/Session"; available: !Theme.classic && Theme.layout !== "luna" }
    Surface { panel: "keys"; file: "keys/Keys"; available: Theme.layout !== "luna" }
    Surface { panel: Theme.classic ? "properties" : "preferences"; file: "preferences/Preferences"; available: !Theme.mac }
    Surface { panel: "snap"; file: "snap/Snap" }
    Surface { panel: "taskview"; file: "taskview/TaskView" }
    Surface { panel: "switcher"; file: "taskview/Switcher" }
    Surface { panel: "walls"; file: "wallpaper/Picker" }
    Surface { panel: "wifi"; file: "connect/Wifi" }
    Surface { panel: "bluetooth"; file: "connect/Devices" }
    Surface { panel: "audio"; file: "connect/Mixer" }
    Surface { panel: "clipboard"; file: "clipboard/Clipboard" }
    Surface { panel: "capture"; file: "capture/Capture" }
    Surface { panel: "battery"; file: "flyouts/Battery" }
    Surface { panel: "center"; file: Theme.gnome || Theme.plasma ? "dashboard/Agenda" : "flyouts/Center"; available: !Theme.hypr }
    Surface { panel: "layouts"; file: "flyouts/Layouts" }
    Surface { panel: "tray"; file: "flyouts/Overflow" }
    Surface { panel: "jump"; file: "flyouts/Jump" }
    Surface { panel: "taskmgr"; file: "taskmgr/TaskManager" }

    Popups {}
    Osd {}
    Polkit {}
    System {
        kind: "cpu"
    }

    System {
        kind: "memory"
    }

    System {
        kind: "temp"
    }
    Lock {}
}
