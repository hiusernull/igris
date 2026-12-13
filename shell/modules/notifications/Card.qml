import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.theme
import qs.components
import qs.services

Island {
    id: root

    required property Notification notification
    property bool popup: false
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical

    signal expired

    function send() {
        const text = reply.text.trim();
        if (text === "" || !notification)
            return;
        notification.sendInlineReply(text);
        reply.text = "";
        if (popup)
            expired();
    }

    implicitHeight: body.implicitHeight + Theme.size.pad * 2 + (Theme.fluent ? 30 : 0)
    color: critical ? Theme.c.errorContainer : Theme.fluent ? (popup ? Theme.acrylic : Theme.alpha(Theme.c.onSurface, 0.04)) : popup ? Theme.c.surfaceContainer : Theme.c.surfaceContainerHigh
    radius: Theme.fluent ? Theme.size.overlay : Theme.size.radius
    border.width: Theme.fluent ? 1 : 0
    border.color: Theme.stroke

    Shade {
        visible: Theme.fluent && root.popup
        radius: root.radius
        depth: 10
    }

    Row {
        visible: Theme.fluent
        x: Theme.size.pad
        y: 10
        spacing: 8

        IconImage {
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: 16
            asynchronous: true
            source: appIcon.source
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.notification?.appName ?? ""
            font.pixelSize: Theme.font.small
            color: root.critical ? Theme.c.onErrorContainer : Theme.c.onSurfaceVariant
        }
    }

    Button {
        visible: Theme.fluent
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 6
        icon: "close"
        iconSize: 14
        implicitWidth: 28
        implicitHeight: 24
        onClicked: root.notification.dismiss()
    }

    Timer {
        running: root.popup && !root.critical && !area.containsMouse && !reply.activeFocus && reply.text === ""
        interval: root.notification?.expireTimeout > 0 ? root.notification.expireTimeout : Settings.notificationSeconds * 1000
        onTriggered: root.expired()
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                root.notification.dismiss();
                return;
            }
            const main = root.notification.actions.find(a => a.identifier === "default");
            if (main)
                main.invoke();
            else
                root.expired();
        }
    }

    Row {
        id: body

        anchors.fill: parent
        anchors.margins: Theme.size.pad
        anchors.topMargin: Theme.size.pad + (Theme.fluent ? 30 : 0)
        spacing: Theme.size.pad

        Item {
            width: 40
            height: 40
            visible: String(image.source) !== "" || String(appIcon.source) !== ""

            ClippingRectangle {
                anchors.fill: parent
                radius: Theme.size.radius - 4
                color: "transparent"
                visible: image.status === Image.Ready

                Image {
                    id: image

                    anchors.fill: parent
                    source: String(root.notification?.image ?? "").startsWith("image://icon/") ? "" : root.notification?.image ?? ""
                    sourceSize: Qt.size(80, 80)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            IconImage {
                id: appIcon

                anchors.centerIn: parent
                visible: image.status !== Image.Ready
                implicitSize: 32
                asynchronous: true
                source: {
                    const name = root.notification?.appIcon ?? "";
                    const found = name === "" ? "" : name.startsWith("/") || name.includes("://") ? name : Quickshell.iconPath(name, true);
                    if (found !== "")
                        return found;
                    if (String(root.notification?.image ?? "").startsWith("image://icon/"))
                        return root.notification.image;
                    const entry = DesktopEntries.heuristicLookup(root.notification?.desktopEntry || root.notification?.appName || "");
                    return entry ? Quickshell.iconPath(entry.icon, true) : "";
                }
            }
        }

        Column {
            width: parent.width - (x > 0 ? 40 + Theme.size.pad : 0) - close.width
            spacing: 4

            Row {
                visible: !Theme.fluent
                width: parent.width
                spacing: 6

                Label {
                    text: root.notification?.appName ?? ""
                    color: root.critical ? Theme.c.onErrorContainer : Theme.c.primary
                    font.pixelSize: Theme.font.small
                    font.weight: Font.Medium
                    width: Math.min(implicitWidth, parent.width)
                }
            }

            Label {
                width: parent.width
                text: root.notification?.summary ?? ""
                color: root.critical ? Theme.c.onErrorContainer : Theme.c.onSurface
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }

            Label {
                width: parent.width
                visible: text !== ""
                text: root.notification?.body ?? ""
                textFormat: Text.StyledText
                color: root.critical ? Theme.c.onErrorContainer : Theme.c.onSurfaceVariant
                wrapMode: Text.Wrap
                maximumLineCount: 4
                onLinkActivated: link => Qt.openUrlExternally(link)
            }

            Flow {
                width: parent.width
                spacing: 6
                visible: actions.count > 0

                Repeater {
                    id: actions

                    model: (root.notification?.actions ?? []).filter(a => a.identifier !== "default")

                    Button {
                        required property NotificationAction modelData

                        width: Theme.fluent ? (parent.width - (actions.count - 1) * 6) / actions.count : implicitWidth
                        text: modelData.text
                        color: Theme.fluent ? Theme.alpha(Theme.c.onSurface, 0.08) : Theme.c.secondaryContainer
                        onClicked: modelData.invoke()
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 32
                radius: Theme.size.radius - 6
                visible: root.notification?.hasInlineReply ?? false
                color: Theme.c.surfaceContainerHighest
                border.width: reply.activeFocus ? 1 : 0
                border.color: Theme.c.primary

                TextInput {
                    id: reply

                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 34
                    verticalAlignment: TextInput.AlignVCenter
                    color: Theme.c.onSurface
                    selectionColor: Theme.c.primary
                    selectedTextColor: Theme.c.onPrimary
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.small
                    clip: true
                    Keys.onReturnPressed: root.send()
                    Keys.onEnterPressed: root.send()
                    Keys.onEscapePressed: {
                        text = "";
                        focus = false;
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: reply.text === ""
                        text: root.notification?.inlineReplyPlaceholder || "Reply"
                        color: Theme.c.onSurfaceVariant
                        font.pixelSize: Theme.font.small
                    }
                }

                Button {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.rightMargin: 4
                    icon: "send"
                    iconSize: 16
                    implicitWidth: 26
                    implicitHeight: 26
                    enabled: reply.text.trim() !== ""
                    onClicked: root.send()
                }
            }
        }

        Button {
            id: close

            visible: !Theme.fluent
            width: visible ? implicitWidth : 0
            icon: "close"
            iconSize: 16
            implicitWidth: 24
            implicitHeight: 24
            onClicked: root.notification.dismiss()
        }
    }
}
