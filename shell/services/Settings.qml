pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../lib/winlayout.js" as Layout

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: (Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/igris"

    property alias syncBrightness: data.syncBrightness
    property alias clock24: data.clock24
    property alias barBottom: data.barBottom
    property alias hyprTitle: data.hyprTitle
    property alias hyprMedia: data.hyprMedia
    property alias kdeBottom: data.kdeBottom
    property alias kdePins: data.kdePins
    property alias kdeFavorites: data.kdeFavorites
    property alias gnomeFavorites: data.gnomeFavorites
    readonly property var defaultPins: ["brave-browser", "google-chrome", "org.telegram.desktop", "discord", "foot", "pcmanfm-qt", "org.neovim.nvim", "btop"]
    property alias pinned: data.pinned
    property alias windowsPinned: data.windowsPinned
    property alias taskbar: data.taskbar
    property alias meters: data.meters
    property alias taskbarSearch: data.taskbarSearch
    property alias taskbarView: data.taskbarView
    property alias taskbarLeft: data.taskbarLeft
    property alias taskbarCorner: data.taskbarCorner
    property alias startFolders: data.startFolders
    property alias quickTiles: data.quickTiles
    property alias startMinimized: data.startMinimized
    property alias panelSizes: data.panelSizes
    property alias windowButtons: data.windowButtons
    property alias snapAssist: data.snapAssist
    property alias gameMode: data.gameMode
    property alias contrast: data.contrast
    property alias dateFormat: data.dateFormat
    property alias weekStart: data.weekStart
    property alias sounds: data.sounds
    property alias taskbarSmall: data.taskbarSmall
    property alias taskbarAll: data.taskbarAll
    property alias taskbarWhere: data.taskbarWhere
    property alias accentBars: data.accentBars
    property alias accentFrames: data.accentFrames
    property alias lockWallpaper: data.lockWallpaper
    property alias taskbarBadges: data.taskbarBadges
    property alias taskbarHide: data.taskbarHide
    property alias recentSearches: data.recentSearches
    property alias desktopNames: data.desktopNames
    property alias accent: data.accent
    property alias accentRecent: data.accentRecent
    property alias runHistory: data.runHistory
    property alias lockWeather: data.lockWeather
    property alias lockStatus: data.lockStatus
    property alias lockMedia: data.lockMedia
    property alias switcherAll: data.switcherAll
    property alias textSize: data.textSize
    property alias desktopIcons: data.desktopIcons
    property alias lunaClock: data.lunaClock
    property alias lunaQuick: data.lunaQuick
    property alias legacyPrograms: data.legacyPrograms
    property alias legacyDocuments: data.legacyDocuments
    property alias classicQuick: data.classicQuick
    property alias classicClock: data.classicClock
    property alias classicSolid: data.classicSolid
    property alias classicIcons: data.classicIcons
    property alias senders: data.senders
    property alias muted: data.muted
    property alias desktopIconSize: data.desktopIconSize
    property alias showDate: data.showDate
    property alias lockOnly: data.lockOnly
    property alias lockMinutes: data.lockMinutes
    property alias screenOffMinutes: data.screenOffMinutes
    property alias notificationSeconds: data.notificationSeconds
    property alias dnd: data.dnd
    property alias launcherResults: data.launcherResults
    property alias animations: data.animations
    property alias transparency: data.transparency
    property alias opacity: data.opacity
    property alias startExpanded: data.startExpanded
    property alias startRecommended: data.startRecommended
    property alias startView: data.startView
    property alias wallpaperDir: data.wallpaperDir
    property alias screenshotDir: data.screenshotDir
    property alias night: data.night
    property alias weather: data.weather
    property alias wallpaperMinutes: data.wallpaperMinutes
    property alias weatherLocation: data.weatherLocation
    property alias lockOnSleep: data.lockOnSleep
    property alias suspendMinutes: data.suspendMinutes
    property alias nightTemperature: data.nightTemperature
    property alias nightScheduled: data.nightScheduled

    readonly property string wallpapers: data.wallpaperDir || Quickshell.env("IGRIS_WALLPAPERS") || home + "/Pictures/Wallpapers"
    readonly property string screenshots: data.screenshotDir || home + "/Pictures/Screenshots"
    readonly property string videos: home + "/Videos/Recordings"

    Process {
        id: mkdir

        command: ["mkdir", "-p", root.dir]
        onExited: file.writeAdapter()
    }

    FileView {
        id: file

        path: root.dir + "/settings.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                mkdir.running = true;
        }

        JsonAdapter {
            id: data

            property bool syncBrightness: false
            property bool clock24: true
            property bool barBottom: true
            property bool hyprTitle: true
            property bool hyprMedia: true
            property bool kdeBottom: true
            property list<string> kdePins: ["pcmanfm-qt", "brave-browser", "firefox", "foot"]
            property list<string> kdeFavorites: root.defaultPins.concat(["igris-settings"])
            property list<string> gnomeFavorites: ["firefox", "org.mozilla.firefox", "brave-browser", "org.gnome.Nautilus", "pcmanfm-qt", "org.gnome.TextEditor", "org.neovim.nvim", "foot", "org.gnome.Software"]
            property list<string> taskbar: ["pcmanfm-qt", "brave-browser", "foot"]
            property bool meters: false
            property list<string> pinned: root.defaultPins
            property list<string> windowsPinned: Layout.initialPins(pinned, root.defaultPins)
            property bool showDate: true
            property bool lockOnly: false
            property int lockMinutes: 5
            property int screenOffMinutes: 10
            property int notificationSeconds: 5
            property bool dnd: false
            property int launcherResults: 8
            property bool animations: true
            property bool transparency: true
            property int opacity: 94
            property bool startExpanded: false
            property bool startRecommended: true
            property string startView: "category"
            property string wallpaperDir: ""
            property string screenshotDir: ""
            property bool night: false
            property bool weather: true
            property int wallpaperMinutes: 0
            property string weatherLocation: ""
            property bool lockOnSleep: true
            property int suspendMinutes: 0
            property int nightTemperature: 4000
            property bool nightScheduled: false
            property int taskbarSearch: 2
            property bool taskbarView: true
            property bool taskbarLeft: false
            property bool taskbarCorner: true
            property list<string> startFolders: ["settings", "explorer"]
            property int textSize: 100
            property bool desktopIcons: true
            property bool lunaClock: true
            property bool lunaQuick: true
            property bool legacyPrograms: true
            property bool legacyDocuments: true
            property bool classicQuick: true
            property bool classicClock: true
            property bool classicSolid: false
            property bool classicIcons: true
            property list<string> senders: []
            property list<string> muted: []
            property int desktopIconSize: 1
            property bool startMinimized: false
            property var panelSizes: ({})
            property bool windowButtons: true
            property bool snapAssist: true
            property bool gameMode: false
            property string contrast: ""
            property string dateFormat: "dd.MM.yyyy"
            property int weekStart: 1
            property bool sounds: true
            property bool taskbarSmall: false
            property bool taskbarAll: true
            property int taskbarWhere: 0
            property bool accentBars: false
            property bool accentFrames: false
            property string lockWallpaper: ""
            property bool taskbarBadges: true
            property bool taskbarHide: false
            property list<string> recentSearches: []
            property list<string> desktopNames: []
            property string accent: ""
            property list<string> accentRecent: []
            property list<string> runHistory: []
            property bool lockWeather: true
            property bool lockStatus: true
            property bool lockMedia: true
            property bool switcherAll: true
            property list<string> quickTiles: ["wifi", "bluetooth", "airplane", "energy", "night", "access", "vpn", "dnd", "mic", "dark", "keyboard", "awake"]
        }
    }
}
