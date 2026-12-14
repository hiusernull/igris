import QtQuick
import qs.components
import qs.services

Column {
    spacing: 6

    StoragePage {
        width: parent.width
    }

    Label {
        topPadding: 14
        bottomPadding: 4
        text: "Save locations"
        font.weight: Font.DemiBold
    }

    Folder {
        width: parent.width
        icon: "screenshot_monitor"
        title: "Screenshots"
        value: Settings.screenshotDir
        fallback: Settings.screenshots
        onSaved: text => Settings.screenshotDir = text
    }
}
