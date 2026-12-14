import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.components
import qs.services
import qs.theme

Overlay {
    name: "dashboard"
    when: Mac.liquid

    content: FocusScope {
        id: stage

        readonly property var adapter: Bluetooth.defaultAdapter
        readonly property var transfers: Search.apps.filter(e => /^(localsend|org\.localsend\.localsend_app|org\.kde\.kdeconnect\.app|org\.gnome\.World\.Warp|org\.x\.Warpinator)$/i.test(e.id))
        readonly property bool privacy: !!Mac.notice
        property bool sharing: false

        Connections {
            target: Panels

            function onOpenChanged() {
                if (Panels.open === "dashboard")
                    stage.sharing = false;
            }
        }

        focus: true
        Keys.onEscapePressed: {
            if (sharing)
                sharing = false;
            else
                Panels.close();
        }

        component NetworkButton: Lens {
            id: control
            required property string glyph
            required property string label
            required property string detail
            required property bool enabledRadio
            signal toggle()
            signal more()

            width: 135
            height: 62
            highlighted: hover.hovered
            HoverHandler { id: hover }

            MouseArea {
                anchors.fill: parent
                onClicked: control.more()
            }

            Rectangle {
                x: 14
                y: 14
                width: 34
                height: 34
                radius: 17
                color: "white"
                Icon {
                    anchors.centerIn: parent
                    name: control.glyph
                    visible: control.glyph !== "nearby"
                    size: 21
                    fill: 1
                    color: control.enabledRadio ? "#007aff" : "#5879a9"
                }
                GlassSymbol {
                    anchors.centerIn: parent
                    kind: "nearby"
                    ink: "#007aff"
                    width: 22
                    visible: control.glyph === "nearby"
                }
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -5
                    onClicked: control.toggle()
                }
            }

            Column {
                x: 54
                width: parent.width - x - 7
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                LiquidLabel { width: parent.width; text: control.label }
                LiquidLabel {
                    width: parent.width
                    text: control.detail
                    font.weight: Font.Medium
                    font.pixelSize: Math.round(11 * Theme.font.zoom)
                }
            }
        }

        component Round: Lens {
            id: round
            required property string glyph
            required property string label
            signal invoke()
            width: 62
            height: 62
            highlighted: hover.hovered
            Accessible.name: label
            Accessible.role: Accessible.Button
            Accessible.onPressAction: invoke()
            HoverHandler { id: hover }
            GlassSymbol {
                anchors.centerIn: parent
                kind: round.glyph
                opacity: round.glyph === "dock" && !Mac.showDock ? 0.56 : 1
            }
            MouseArea {
                anchors.fill: parent
                onClicked: round.invoke()
            }
        }

        component Transport: Icon {
            id: transport
            required property bool available
            signal invoke()
            width: 37
            height: 38
            size: 26
            color: "white"
            fill: 1
            opacity: !available ? (name === "play_arrow" ? 0.68 : 0.32) : hit.containsMouse ? 0.76 : 1
            MouseArea {
                id: hit
                anchors.fill: parent
                hoverEnabled: true
                onClicked: if (transport.available) transport.invoke()
            }
        }

        Item {
            id: cluster
            anchors.top: parent.top
            anchors.topMargin: -6
            anchors.right: parent.right
            anchors.rightMargin: 4
            width: 281
            height: stage.privacy ? 454 : 427
            transformOrigin: Item.TopRight
            scale: Math.max(0.1, Math.min(1, (stage.width - 4) / width, (stage.height - 4) / height))

            Lens {
                visible: stage.privacy
                anchors.horizontalCenter: parent.horizontalCenter
                width: activity.implicitWidth + 23
                height: 23
                Row {
                    id: activity
                    anchors.centerIn: parent
                    spacing: 5
                    Rectangle {
                        width: 15
                        height: 15
                        radius: 7.5
                        color: Mac.notice.startsWith("Screen") ? "#985bff" : "#fe8d11"
                        Icon {
                            anchors.centerIn: parent
                            name: Mac.notice.startsWith("Screen") ? "screen_record" : "mic"
                            color: "white"
                            size: 11
                            fill: 1
                        }
                    }
                    LiquidLabel { text: Mac.notice }
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: Panels.settings("privacy")
                }
            }

            Item {
                id: grid
                width: parent.width
                height: 427
                y: stage.privacy ? 29 : 0
                visible: !stage.sharing

                NetworkButton {
                    glyph: "wifi"
                    label: "Wi-Fi"
                    detail: !Net.wifi ? "Unavailable" : Net.active?.name || (enabledRadio ? "On" : "Off")
                    enabledRadio: Networking.wifiEnabled && !!Net.wifi
                    onToggle: Net.wifi ? Net.toggleWifi() : Panels.toggle("wifi")
                    onMore: Panels.toggle("wifi")
                }
                NetworkButton {
                    y: 73
                    glyph: "bluetooth"
                    label: "Bluetooth"
                    detail: !stage.adapter ? "Unavailable" : enabledRadio ? "On" : "Off"
                    enabledRadio: stage.adapter?.enabled ?? false
                    onToggle: {
                        if (stage.adapter)
                            stage.adapter.enabled = !stage.adapter.enabled;
                        else
                            Panels.toggle("bluetooth");
                    }
                    onMore: Panels.toggle("bluetooth")
                }
                NetworkButton {
                    y: 146
                    glyph: "nearby"
                    label: "Sharing"
                    detail: stage.transfers[0]?.name ?? "Options"
                    enabledRadio: true
                    onToggle: stage.transfers.length ? Search.launch(stage.transfers[0]) : (stage.sharing = true)
                    onMore: stage.sharing = true
                }

                Lens {
                    x: 146
                    width: 135
                    height: 135
                    radius: 31
                    MouseArea {
                        anchors.fill: parent
                        onClicked: Panels.toggle("audio")
                    }
                    Rectangle {
                        x: 14
                        y: 14
                        width: 38
                        height: 38
                        radius: 10
                        color: "#28ffffff"
                        Image {
                            anchors.fill: parent
                            source: Media.art
                            fillMode: Image.PreserveAspectCrop
                            sourceSize: Qt.size(76, 76)
                            asynchronous: true
                        }
                    }
                    LiquidLabel {
                        x: 14
                        y: Media.artist ? 58 : 69
                        width: parent.width - 25
                        text: Media.player ? Media.title : "Not Playing"
                    }
                    LiquidLabel {
                        x: 14
                        y: 74
                        width: parent.width - 25
                        text: Media.artist
                        font.weight: Font.Normal
                        font.pixelSize: 11
                    }
                    Row {
                        y: 87
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 2
                        Transport {
                            name: "fast_rewind"
                            available: Media.player?.canGoPrevious ?? false
                            onInvoke: Media.player?.previous()
                        }
                        Transport {
                            name: Media.live ? "pause" : "play_arrow"
                            size: 31
                            available: !!Media.player
                            onInvoke: Media.player?.togglePlaying()
                        }
                        Transport {
                            name: "fast_forward"
                            available: Media.player?.canGoNext ?? false
                            onInvoke: Media.player?.next()
                        }
                    }
                }

                Round { x: 146; y: 146; label: "Mission Control"; glyph: "spaces"; onInvoke: Panels.toggle("taskview") }
                Round { x: 219; y: 146; label: "Displays"; glyph: "screens"; onInvoke: Panels.settings("display") }
                Round { y: 219; label: "Dark Mode"; glyph: "contrast"; onInvoke: Quickshell.execDetached(["igris", "mode"]) }
                Round { x: 73; y: 219; label: "Show Dock"; glyph: "dock"; onInvoke: Mac.showDock = !Mac.showDock }

                Lens {
                    x: 146
                    y: 219
                    width: 135
                    height: 62
                    highlighted: focusHover.hovered
                    HoverHandler { id: focusHover }
                    Rectangle {
                        x: 14
                        y: 14
                        width: 34
                        height: 34
                        radius: 17
                        color: Settings.dnd ? "white" : "#40ffffff"
                        Icon {
                            anchors.centerIn: parent
                            name: "bedtime"
                            size: 22
                            fill: 1
                            color: Settings.dnd ? "#6254ee" : "white"
                        }
                    }
                    LiquidLabel {
                        x: 54
                        height: parent.height
                        text: "Focus"
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: Settings.dnd = !Settings.dnd
                    }
                }

                LiquidLevel { y: 292; width: parent.width; audio: false }
                LiquidLevel { y: 365; width: parent.width; audio: true }
            }

            Column {
                visible: stage.sharing
                y: grid.y
                spacing: 11
                width: parent.width

                Lens {
                    width: parent.width
                    height: 45
                    LiquidLabel { x: 18; height: parent.height; text: "‹   Sharing" }
                    MouseArea { anchors.fill: parent; onClicked: stage.sharing = false }
                }
                Repeater {
                    model: stage.sharing ? stage.transfers : []
                    Lens {
                        required property var modelData
                        width: parent.width
                        height: 45
                        LiquidLabel { x: 18; height: parent.height; text: parent.modelData.name }
                        MouseArea { anchors.fill: parent; onClicked: Search.launch(parent.modelData) }
                    }
                }
                Lens {
                    width: parent.width
                    height: 45
                    LiquidLabel { x: 18; height: parent.height; text: "Bluetooth Devices" }
                    MouseArea { anchors.fill: parent; onClicked: Panels.toggle("bluetooth") }
                }
                Lens {
                    width: parent.width
                    height: 45
                    LiquidLabel { x: 18; height: parent.height; text: "Compose Email…" }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Panels.close();
                            Quickshell.execDetached(["xdg-email"]);
                        }
                    }
                }
            }
        }
    }
}
