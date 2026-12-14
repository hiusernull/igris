pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower

Singleton {
    property bool quiet: false
    property int profile: PowerProfile.Balanced

    function play(on) {
        if (on === Settings.gameMode)
            return;
        Settings.gameMode = on;
        if (on) {
            quiet = Settings.dnd;
            profile = PowerProfiles.profile;
            Settings.dnd = true;
            if (PowerProfiles.hasPerformanceProfile)
                PowerProfiles.profile = PowerProfile.Performance;
        } else {
            Settings.dnd = quiet;
            PowerProfiles.profile = profile;
        }
    }
}
