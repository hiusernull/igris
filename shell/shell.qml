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
    readonly property var eager: [Shot, Settings, Record]

    settings.watchFiles: false

    LazyLoader {
        active: Theme.classic
        ClassicShell {}
    }

    Variants {
        model: Theme.layout === "taskbar" ? (Settings.taskbarAll || !Theme.fluent ? Quickshell.screens : Quickshell.screens.slice(0, 1)) : []

        Bar {}
    }

    Variants {
        model: Theme.layout === "dock" ? Quickshell.screens : []

        MenuBar {}
    }

    Variants {
        model: Theme.layout === "gnome" ? Quickshell.screens : []

        TopBar {}
    }

    Variants {
        model: Theme.layout === "panel" ? Quickshell.screens : []

        Panel {}
    }

    Variants {
        model: Theme.layout === "dock" ? Quickshell.screens : []

        Dock {}
    }

    LazyLoader {
        active: Theme.style === "macos"
        MacOS.Surfaces {}
    }

    LazyLoader {
        active: Theme.layout === "luna"

        Scope {
            Variants {
                model: Quickshell.screens
                LunaBar {}
            }

            LunaStart {}
            LunaGroup {}
            LunaOff {}
            LunaDesk {}
            LunaSound {}
            LunaLink {}
            LunaRun {}
            LunaFind {}
            LunaHelp {}
            LunaPanel {}
            LunaDate {}
            LunaAccount {}
            LunaDisplay {}
            LunaAbout {}
            LunaPrint {}
            LunaRecent {}
            LunaLog {}
        }
    }

    LazyLoader {
        active: Theme.fluent

        Scope {
            Launcher {}
            Quick {}
            Widgets {}
            Links {}
            Project {}
            Run {}
            WindowMenu {}
            TrayMenu {}
            Assist {}
            Desktop {}
            Frames {}
            Picker {}
        }
    }

    Popups {}
    Osd {}
    Grid {}
    Kickoff {}
    Dashboard {}
    Snap {}
    TaskView {}
    Switcher {}
    Wallpaper.Picker {}
    Session {
        when: !Theme.classic && Theme.layout !== "luna"
    }

    Connect.Wifi {}
    Connect.Devices {}
    Connect.Mixer {}
    Polkit {}
    Keys {}
    Preferences { when: Theme.style !== "macos" }
    Clipboard {}
    Capture {}
    Battery {}
    Center {}
    Layouts {}
    Sidebar {}
    Forecast {}
    Overflow {}
    Jump {}

    TaskManager {}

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
