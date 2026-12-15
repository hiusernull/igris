pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property string state: Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"
    readonly property string schemePath: state + "/igris/scheme.json"

    property string mode: "dark"
    property string style: ""
    readonly property string layout: ({
            windows: "taskbar",
            "2000": "classic",
            macos: "dock",
            gnome: "gnome",
            hyprland: "hypr",
            terminal: "terminal",
            kde: "panel",
            xp: "luna"
        })[style] ?? (style ? "taskbar" : "")
    readonly property bool classic: style === "2000"
    readonly property bool luna: style === "xp"
    readonly property bool legacy: classic || luna
    readonly property bool hypr: style === "hyprland"
    readonly property bool gnome: style === "gnome"
    readonly property bool plasma: style === "kde"
    readonly property bool bottom: legacy || (plasma ? Settings.kdeBottom : layout === "taskbar" && Settings.barBottom)
    property string wallpaper: ""
    property var scheme: ({
        primary: "#a8c7fa",
        onPrimary: "#0b305f",
        primaryContainer: "#284777",
        onPrimaryContainer: "#d6e3ff",
        secondary: "#bec6dc",
        onSecondary: "#283141",
        secondaryContainer: "#3e4759",
        onSecondaryContainer: "#dae2f9",
        tertiary: "#ddbce0",
        onTertiary: "#3f2844",
        tertiaryContainer: "#573e5c",
        onTertiaryContainer: "#fad8fd",
        error: "#ffb4ab",
        onError: "#690005",
        errorContainer: "#93000a",
        onErrorContainer: "#ffdad6",
        background: "#111318",
        onBackground: "#e2e2e9",
        surface: "#111318",
        surfaceDim: "#0e1015",
        surfaceBright: "#37393e",
        surfaceContainerLowest: "#0c0e13",
        surfaceContainerLow: "#191c20",
        surfaceContainer: "#1d2024",
        surfaceContainerHigh: "#282a2f",
        surfaceContainerHighest: "#33353a",
        onSurface: "#e2e2e9",
        onSurfaceVariant: "#c4c6d0",
        outline: "#8e9099",
        outlineVariant: "#44474f",
        inverseSurface: "#e2e2e9",
        inverseOnSurface: "#2e3036",
        inversePrimary: "#415f91",
        shadow: "#000000",
        scrim: "#000000"
    })
    readonly property var contrasts: ({
            aquatic: { primary: "#8ee3f0", onPrimary: "#000000", surface: "#202020", surfaceContainerLowest: "#000000", surfaceContainerLow: "#1a1a1a", surfaceContainer: "#202020", surfaceContainerHigh: "#2b2b2b", surfaceContainerHighest: "#333333", onSurface: "#ffffff", onSurfaceVariant: "#ffff00", outline: "#ffffff", outlineVariant: "#ffffff", error: "#ff6060", tertiary: "#ffff00" },
            desert: { primary: "#903909", onPrimary: "#ffffff", surface: "#fffaef", surfaceContainerLowest: "#ffffff", surfaceContainerLow: "#fffaef", surfaceContainer: "#fffaef", surfaceContainerHigh: "#f5eedd", surfaceContainerHighest: "#ece3cc", onSurface: "#3d3d3d", onSurfaceVariant: "#1c5e75", outline: "#3d3d3d", outlineVariant: "#3d3d3d", error: "#b40000", tertiary: "#1c5e75" },
            dusk: { primary: "#a1bfde", onPrimary: "#000000", surface: "#2d3236", surfaceContainerLowest: "#1f2326", surfaceContainerLow: "#2d3236", surfaceContainer: "#2d3236", surfaceContainerHigh: "#3a4045", surfaceContainerHighest: "#454c52", onSurface: "#ffffff", onSurfaceVariant: "#b6f6f0", outline: "#ffffff", outlineVariant: "#b6f6f0", error: "#ff8a80", tertiary: "#b6f6f0" },
            night: { primary: "#ffee32", onPrimary: "#000000", surface: "#000000", surfaceContainerLowest: "#000000", surfaceContainerLow: "#000000", surfaceContainer: "#000000", surfaceContainerHigh: "#101010", surfaceContainerHighest: "#1a1a1a", onSurface: "#ffffff", onSurfaceVariant: "#8080ff", outline: "#ffffff", outlineVariant: "#ffffff", error: "#ff6060", tertiary: "#3ff23f" }
        })
    readonly property var classicScheme: classic ? Object.assign({}, scheme, {
            primary: "#0a246a", onPrimary: "#ffffff", primaryContainer: "#a6caf0", onPrimaryContainer: "#000000",
            background: "#d4d0c8", onBackground: "#000000", surface: "#d4d0c8", onSurface: "#000000",
            surfaceContainer: "#d4d0c8", surfaceContainerLow: "#d4d0c8", surfaceContainerLowest: "#ffffff",
            surfaceContainerHigh: "#e5e3de", surfaceContainerHighest: "#ffffff", onSurfaceVariant: "#353535",
            outline: "#404040", outlineVariant: "#808080", error: "#900000", onError: "#ffffff"
        }) : scheme
    readonly property var desktopScheme: luna ? Object.assign({}, scheme, {
            primary: "#316ac5", onPrimary: "#ffffff", primaryContainer: "#dceaff", onPrimaryContainer: "#003399",
            background: "#ece9d8", onBackground: "#000000", surface: "#ffffff", onSurface: "#000000",
            surfaceContainer: "#ffffff", surfaceContainerLow: "#ece9d8", surfaceContainerLowest: "#ffffff",
            surfaceContainerHigh: "#e6efff", surfaceContainerHighest: "#d6dff7", onSurfaceVariant: "#384d70",
            outline: "#003c74", outlineVariant: "#7f9db9", error: "#990000", onError: "#ffffff"
        }) : classicScheme
    readonly property var c: Settings.contrast !== "" && contrasts[Settings.contrast] ? Object.assign({}, desktopScheme, contrasts[Settings.contrast]) : desktopScheme

    readonly property Loader fluentFonts: Loader {
        active: root.fluent
        sourceComponent: QtObject {
            readonly property FontLoader line: FontLoader {
                source: Qt.resolvedUrl("../assets/fonts/FluentSystemIcons-Regular.ttf")
            }
            readonly property FontLoader solid: FontLoader {
                source: Qt.resolvedUrl("../assets/fonts/FluentSystemIcons-Filled.ttf")
            }
        }
    }

    readonly property FontLoader symbols: FontLoader {
        source: Qt.resolvedUrl("../assets/fonts/IgrisSymbols.ttf")
    }

    readonly property QtObject font: QtObject {
        readonly property string sans: ({
                "2000": "Liberation Sans",
                windows: "Inter Variable",
                gnome: "Adwaita Sans",
                hyprland: "Inter",
                kde: "Noto Sans",
                xp: "Liberation Sans"
            })[root.style] ?? "Inter Variable"
        readonly property string mono: "JetBrains Mono"
        readonly property string icon: root.symbols.status === FontLoader.Ready ? root.symbols.name : "Material Symbols Rounded"
        readonly property real zoom: Settings.textSize / 100
        readonly property int small: Math.round(11 * zoom)
        readonly property int body: Math.round((root.classic ? 12 : root.luna ? 11 : 13) * zoom)
        readonly property int title: Math.round((root.legacy ? 13 : 16) * zoom)
        readonly property int display: 44
    }

    readonly property QtObject size: QtObject {
        readonly property int bar: ({
                "2000": 28,
                windows: Settings.taskbarSmall ? 36 : 48,
                macos: 30,
                gnome: 32,
                hyprland: 44,
                kde: 54,
                xp: 30
            })[root.style] ?? 38
        readonly property int gap: 8
        readonly property int pad: 12
        readonly property int radius: ({
                "2000": 0,
                windows: 8,
                macos: 14,
                gnome: 16,
                hyprland: 18,
                kde: 8,
                xp: 4
            })[root.style] ?? 12
        readonly property int overlay: ({
                "2000": 0,
                windows: 8,
                macos: 20,
                gnome: 24,
                hyprland: 22,
                kde: 7,
                xp: 4
            })[root.style] ?? 18
        readonly property int control: ({
                "2000": 0,
                windows: 4,
                macos: 6,
                gnome: 8,
                hyprland: 10,
                kde: 3,
                xp: 3
            })[root.style] ?? 6
        readonly property int round: root.classic ? 0 : 999
        readonly property int border: 1
    }

    readonly property QtObject anim: QtObject {
        readonly property int fast: !root.classic && Settings.animations ? 120 : 0
        readonly property int normal: !root.classic && Settings.animations ? 200 : 0
        readonly property int slow: !root.classic && Settings.animations ? 320 : 0
    }

    readonly property bool windowsFamily: fluent || legacy
    readonly property bool fluent: style === "windows"
    readonly property bool mac: style === "macos"
    readonly property color macAccent: Settings.contrast ? c.primary : Settings.accent || "#087afb"
    readonly property color macInk: macAccent.r * 0.299 + macAccent.g * 0.587 + macAccent.b * 0.114 > 0.61 ? "#17171a" : "#ffffff"
    property bool liquid: false
    readonly property bool glass: mac && liquid && Settings.transparency && !Settings.contrast
    readonly property color macCard: Settings.contrast ? c.surface : glass ? (mode === "dark" ? "#b3444245" : "#beffffff") : mode === "dark" ? "#37373a" : "#ffffff"
    readonly property color macSurface: {
        if (Settings.contrast)
            return c.surface;
        const dark = mode === "dark";
        const base = glass ? (dark ? "#e0262529" : "#e8f5f5f7") : (dark ? "#272729" : "#f4f4f6");
        const density = glass ? (dark ? 224 : 232) / 255 : 1;
        return Settings.transparency ? alpha(base, Math.max(0.72, Math.min(1, density + (Settings.opacity - 94) / 100))) : base;
    }
    readonly property color stroke: classic ? c.outlineVariant : mode === "light" ? Qt.rgba(0, 0, 0, 0.08) : Qt.rgba(1, 1, 1, 0.09)
    readonly property color tinted: alpha(Qt.tint(c.surfaceContainer, alpha(c.primary, mode === "dark" ? 0.35 : 0.25)), Settings.transparency ? Math.max(0.5, Math.min(1, Settings.opacity / 100)) : 1)
    readonly property color acrylic: classic ? c.surfaceContainer : alpha(fluent ? c.surfaceContainer : c.surfaceContainerLow, Settings.transparency ? Math.max(0.5, Math.min(1, Settings.opacity / 100)) : 1)

    function alpha(color, value) {
        return Qt.alpha(color, value);
    }

    FileView {
        path: root.schemePath
        onLoadFailed: if (!root.style) root.style = "windows"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text());
                root.mode = data.mode;
                root.style = data.style ?? "windows";
                root.wallpaper = data.wallpaper;
                root.scheme = Object.assign({}, root.scheme, data.colors);
            } catch (e) {
                console.warn("igris: invalid scheme", e);
                if (!root.style)
                    root.style = "windows";
            }
        }
    }
}
