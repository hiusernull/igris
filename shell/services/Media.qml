pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

Singleton {
    id: root

    readonly property var players: Mpris.players.values
    readonly property MprisPlayer player: players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool live: player?.isPlaying ?? false
    property bool playing: false
    readonly property string title: player?.trackTitle || "Nothing playing"
    readonly property string artist: player?.trackArtist || player?.identity || ""
    readonly property string art: player?.trackArtUrl ?? ""

    onLiveChanged: settle.restart()
    Component.onCompleted: playing = live

    Timer {
        id: settle

        interval: 800
        onTriggered: root.playing = root.live
    }

    IpcHandler {
        target: "media"

        function toggle(): void {
            root.player?.togglePlaying();
        }

        function next(): void {
            root.player?.next();
        }

        function previous(): void {
            root.player?.previous();
        }
    }
}
