pragma Singleton

import QtQuick
import Quickshell
import "../lib/fuzzy.js" as Fuzzy

Singleton {
    id: root

    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    readonly property var actions: [
        { name: "Lock", comment: "Lock the session", glyph: "lock", run: () => Panels.locked = true },
        { name: "Dark mode", comment: "Switch the scheme to dark", glyph: "dark_mode", run: () => Quickshell.execDetached(["igris", "mode", "dark"]) },
        { name: "Light mode", comment: "Switch the scheme to light", glyph: "light_mode", run: () => Quickshell.execDetached(["igris", "mode", "light"]) },
        { name: "Random wallpaper", comment: "From the wallpaper folder", glyph: "shuffle", run: () => Quickshell.execDetached(["igris", "wall", "random"]) },
        { name: "Gradient wallpaper", comment: "Paint one from the scheme", glyph: "gradient", run: () => Quickshell.execDetached(["igris", "gradient"]) },
        { name: "Pick a color", comment: "Copy a color from the screen", glyph: "colorize", run: () => Quickshell.execDetached(["igris", "pick"]) },
        { name: "Screenshot region", comment: "Select an area", glyph: "crop", run: () => Shot.take("region") },
        { name: "Screenshot output", comment: "The whole focused output", glyph: "fullscreen", run: () => Shot.take("screen") },
        { name: "Record region", comment: "Until stopped from the bar", glyph: "videocam", run: () => Record.start("region") },
        { name: "Record output", comment: "Until stopped from the bar", glyph: "screen_record", run: () => Record.start("screen") },
        { name: "Do not disturb", comment: Settings.dnd ? "On" : "Off", glyph: "do_not_disturb_on", run: () => Settings.dnd = !Settings.dnd },
        { name: "Awake", comment: Display.awake ? "On" : "Off", glyph: "coffee", run: () => Display.awake = !Display.awake },
        { name: "Night light", comment: Settings.night ? "On" : "Off", glyph: "nightlight", run: () => Settings.night = !Settings.night },
        { name: "Clipboard", comment: "History", glyph: "content_paste", panel: "clipboard" },
        { name: "Wi-Fi", comment: "Networks", glyph: "wifi", panel: "wifi" },
        { name: "Bluetooth", comment: "Devices", glyph: "bluetooth", panel: "bluetooth" },
        { name: "Sound", comment: "Outputs, inputs and apps", glyph: "volume_up", panel: "audio" },
        { name: "Wallpapers", comment: "Choose an image", glyph: "wallpaper", panel: "walls" },
        { name: "Preferences", comment: "Settings", glyph: "settings", panel: "preferences" },
        { name: "Shortcuts", comment: "Every key binding", glyph: "keyboard", panel: "keys" },
        { name: "Power", comment: "Suspend, log out, restart or shut down", glyph: "power_settings_new", panel: "session" }
    ]
    readonly property var pages: [
        {
            key: "home",
            words: "home overview device recommended start ana sayfa",
            name: "Home",
            icon: "home"
        },
        {
            key: "system",
            words: "system display sound notifications power storage multitasking clipboard about sistem",
            name: "System",
            icon: "desktop_windows"
        },
        {
            key: "multitasking",
            group: "system",
            words: "snap windows alt tab desktops multitasking pencere yasla çoklu görev",
            name: "Multitasking",
            icon: "splitscreen"
        },
        {
            key: "clipboard",
            group: "system",
            words: "clipboard history pin paste copy pano geçmiş sabitle",
            name: "Clipboard",
            icon: "content_paste"
        },
        {
            key: "network",
            words: "wifi wi-fi ethernet internet network vpn wireguard openvpn airplane adapter ip saved networks ağ kablosuz uçak modu",
            name: "Network & internet",
            icon: "wifi"
        },
        {
            key: "bluetooth",
            words: "bluetooth devices pair headphones mouse touchpad tap scroll pointer speed primary button keyboard cihaz fare dokunmatik",
            name: "Bluetooth & devices",
            icon: "bluetooth"
        },
        {
            key: "sound",
            group: "system",
            words: "sound volume audio microphone mic output input ses mikrofon",
            name: "Sound",
            icon: "volume_up"
        },
        {
            key: "themes",
            group: "personalization",
            words: "design windows macos gnome kde xp luna 2000 classic dark light tema tasarım",
            name: "Themes",
            icon: "style"
        },
        {
            key: "personalization",
            words: "color colour wallpaper transparency opacity animations lock screen fonts typeface taskbar start renk duvar saydamlık kilit ekranı yazı tipi",
            name: "Personalization",
            icon: "palette"
        },
        {
            key: "display",
            group: "system",
            words: "brightness night light screen scale ekran parlaklık",
            name: "Display",
            icon: "desktop_windows"
        },
        {
            key: "accounts",
            words: "account user profile picture photo face sign in hesap kullanıcı profil resim",
            name: "Accounts",
            icon: "person"
        },
        {
            key: "time",
            words: "clock date 24 hour saat tarih language keyboard layout zone region dil klavye saat dilimi",
            name: "Time & language",
            icon: "schedule"
        },
        {
            key: "gaming",
            words: "gaming game mode captures record oyun modu kayıt",
            name: "Gaming",
            icon: "sports_esports"
        },
        {
            key: "power",
            group: "system",
            words: "battery lock sleep idle suspend pil kilit uyku",
            name: "Power & lock",
            icon: "battery_full"
        },
        {
            key: "notifications",
            group: "system",
            words: "dnd do not disturb bildirim",
            name: "Notifications",
            icon: "notifications"
        },
        {
            key: "apps",
            words: "apps pinned applications launcher results uygulama",
            name: "Apps",
            icon: "apps"
        },
        {
            key: "weather",
            words: "location city forecast hava konum",
            name: "Weather",
            icon: "partly_cloudy_day"
        },
        {
            key: "storage",
            group: "system",
            words: "folders screenshots recordings klasör",
            name: "Storage",
            icon: "folder"
        },
        {
            key: "access",
            words: "accessibility text size pointer cursor animation transparency contrast erişilebilirlik metin boyutu imleç",
            name: "Accessibility",
            icon: "accessibility"
        },
        {
            key: "privacy",
            words: "privacy security camera microphone location permissions gizlilik güvenlik kamera mikrofon izin",
            name: "Privacy & security",
            icon: "shield"
        },
        {
            key: "update",
            words: "update upgrade packages pacman güncelleme paket",
            name: "System update",
            icon: "autorenew"
        },
        {
            key: "about",
            group: "system",
            words: "version system doctor hakkında sürüm",
            name: "About",
            icon: "info"
        }
    ]
    readonly property var options: [
        { name: "Night light", path: "display", icon: "nightlight", words: "blue light warm screen gece ışığı" },
        { name: "Brightness", path: "display", icon: "brightness_6", words: "screen dim parlaklık" },
        { name: "Display scale and resolution", path: "display", icon: "desktop_windows", words: "dpi zoom size ölçek çözünürlük" },
        { name: "Volume", path: "sound", icon: "volume_up", words: "audio loud ses seviyesi" },
        { name: "Input device and microphone", path: "sound", icon: "mic", words: "mic recording mikrofon" },
        { name: "Do not disturb", path: "notifications", icon: "notifications_off", words: "quiet focus rahatsız etmeyin" },
        { name: "App notifications", path: "notifications", icon: "notifications", words: "mute app alerts bildirim" },
        { name: "Screen timeout", path: "power", icon: "schedule", words: "sleep idle display off ekran zaman aşımı" },
        { name: "Battery and power mode", path: "power", icon: "battery_full", words: "energy saver pil enerji" },
        { name: "Clean up disk space", path: "storage", icon: "delete_sweep", words: "free space cleanup recycle bin trash disk temizleme" },
        { name: "Snap windows", path: "multitasking", icon: "splitscreen", words: "snap assist layout yaslama" },
        { name: "Alt+Tab windows", path: "multitasking", icon: "window", words: "switcher desktops alt tab" },
        { name: "Clipboard history", path: "clipboard", icon: "content_paste", words: "copy paste pin pano" },
        { name: "Device specifications", path: "about", icon: "info", words: "pc name processor ram cihaz özellikleri" },
        { name: "Mouse pointer speed", path: "bluetooth/Mouse", icon: "speed", words: "cursor sensitivity fare hızı" },
        { name: "Printers & scanners", path: "bluetooth/Printers & scanners", icon: "print", words: "printer scanner yazıcı tarayıcı cups" },
        { name: "Primary mouse button", path: "bluetooth/Mouse", icon: "mouse", words: "left handed right fare tuşu" },
        { name: "Mouse scroll speed", path: "bluetooth/Mouse", icon: "swap_vert", words: "wheel lines kaydırma" },
        { name: "Touchpad tap to click", path: "bluetooth/Touchpad", icon: "touch_app", words: "tap touchpad dokunmatik" },
        { name: "Touchpad scrolling direction", path: "bluetooth/Touchpad", icon: "swap_vert", words: "natural scroll reverse dokunmatik" },
        { name: "Pair a Bluetooth device", path: "bluetooth", icon: "bluetooth", words: "add device headphones eşleştir" },
        { name: "Wi-Fi", path: "network", icon: "wifi", words: "wireless network kablosuz" },
        { name: "VPN", path: "network/VPN", icon: "vpn_key", words: "wireguard openvpn tunnel" },
        { name: "Proxy", path: "network/Proxy", icon: "public", words: "proxy server vekil sunucu" },
        { name: "Contrast themes", path: "access", icon: "contrast", words: "high contrast aquatic desert dusk night sky karşıtlık" },
        { name: "Mobile hotspot", path: "network/Mobile hotspot", icon: "wifi_tethering", words: "hotspot tethering share internet erişim noktası" },
        { name: "Airplane mode", path: "network", icon: "airplanemode_active", words: "flight radio uçak modu" },
        { name: "Network adapters", path: "network/Advanced network settings", icon: "lan", words: "ethernet adapter disable ip saved forget ağ bağdaştırıcı" },
        { name: "Accent color", path: "personalization/Colors", icon: "palette", words: "color colour theme vurgu rengi" },
        { name: "Dark mode", path: "personalization/Colors", icon: "dark_mode", words: "light theme mode karanlık aydınlık" },
        { name: "Transparency effects", path: "personalization/Colors", icon: "blur_on", words: "acrylic blur saydamlık" },
        { name: "Background", path: "personalization", icon: "wallpaper", words: "wallpaper slideshow picture duvar kağıdı" },
        { name: "Lock screen", path: "personalization/Lock screen", icon: "lock", words: "lock screen weather kilit ekranı" },
        { name: "Taskbar alignment", path: "personalization/Taskbar", icon: "window", words: "left center taskbar görev çubuğu" },
        { name: "Automatically hide the taskbar", path: "personalization/Taskbar", icon: "window", words: "auto hide taskbar gizle" },
        { name: "Start folders", path: "personalization/Start › Folders", icon: "folder", words: "start menu power folders başlat klasör" },
        { name: "Fonts", path: "personalization/Fonts", icon: "text_fields", words: "typeface font yazı tipi" },
        { name: "Desktop icons", path: "personalization", icon: "computer", words: "this pc recycle bin masaüstü simgeleri" },
        { name: "Installed apps", path: "apps/Installed apps", icon: "apps", words: "uninstall remove programs kaldır" },
        { name: "Default apps", path: "apps/Default apps", icon: "open_in_new", words: "browser default open with varsayılan" },
        { name: "Startup apps", path: "apps/Startup", icon: "schedule", words: "autostart login başlangıç" },
        { name: "Profile picture", path: "accounts", icon: "person", words: "avatar photo profil resmi" },
        { name: "Change password", path: "accounts", icon: "password", words: "password passwd parola şifre" },
        { name: "Time zone", path: "time", icon: "schedule", words: "timezone clock saat dilimi" },
        { name: "Keyboard layout", path: "time", icon: "keyboard", words: "language input klavye düzeni" },
        { name: "Text size", path: "access", icon: "text_fields", words: "font size bigger metin boyutu" },
        { name: "Mouse pointer size", path: "access", icon: "near_me", words: "cursor size imleç boyutu" },
        { name: "Animation effects", path: "access", icon: "animation", words: "motion reduce animasyon" },
        { name: "Camera privacy", path: "privacy", icon: "shield", words: "webcam camera kamera" },
        { name: "Check for updates", path: "update", icon: "autorenew", words: "upgrade pacman güncelleme" }
    ]
    readonly property var builtin: [
        { id: "igris-settings", name: "Settings", genericName: "Ayarlar", keywords: "settings preferences ayarlar tercihler themes temalar tasarım design control panel transparency saydamlık opacity", comment: "Themes, display, power, apps and more", glyph: "settings", panel: "preferences" },
        { id: "igris-themes", name: "Themes", genericName: "Temalar", keywords: "theme tema windows mac macos gnome kde xp luna 2000 classic design tasarım dark light karanlık aydınlık", comment: "Design style and colors", glyph: "style", panel: "preferences" }
    ]

    function mode(text) {
        return text.startsWith(">") ? "run" : text.startsWith("?") ? "web" : text.startsWith(":") ? "actions" : text.startsWith(".") ? "emoji" : "apps";
    }

    function rest(text) {
        return text.slice(1).trim();
    }

    function answer(text) {
        return mode(text) === "apps" ? Fuzzy.calc(text) ?? "" : "";
    }

    function find(text, limit) {
        const kind = mode(text);
        if (kind === "apps")
            return Fuzzy.rank(text, builtin.concat(apps), limit, Launches.counts);
        if (kind === "actions")
            return Fuzzy.rank(rest(text), actions, limit, null);
        if (kind === "emoji") {
            Emoji.wanted = true;
            return Fuzzy.rank(rest(text), Emoji.list, limit, null);
        }
        return [];
    }

    function launch(entry) {
        if (!entry)
            return;
        if (entry.emoji) {
            Emoji.copy(entry);
            Panels.close();
            return;
        }
        if (entry.glyph) {
            if (entry.panel) {
                Panels.toggle(entry.panel);
            } else {
                Panels.close();
                entry.run();
            }
            return;
        }
        Launches.record(entry.id);
        entry.execute();
        Panels.close();
    }

    function accept(text, entry) {
        const kind = mode(text);
        const arg = rest(text);
        const sum = answer(text);
        if (kind === "run" && arg) {
            Quickshell.execDetached(["igris", "open", arg]);
            Panels.close();
        } else if (kind === "web" && arg) {
            Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(arg));
            Panels.close();
        } else if (sum) {
            Quickshell.clipboardText = sum;
            Panels.close();
        } else {
            launch(entry);
        }
    }
}
