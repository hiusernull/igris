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

    implicitHeight: body.implicitHeight + Theme.size.pad * 2
    color: critical ? Theme.c.errorContainer : popup ? Theme.c.surfaceContainer : Theme.c.surfaceContainerHigh

    Timer {
        running: root.popup && !root.critical && !area.containsMouse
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
                    source: root.notification?.image ?? ""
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
                    return name === "" ? "" : name.startsWith("/") || name.includes("://") ? name : Quickshell.iconPath(name, true);
                }
            }
        }

        Column {
            width: parent.width - (x > 0 ? 40 + Theme.size.pad : 0) - close.width
            spacing: 4

            Row {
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

                        text: modelData.text
                        color: Theme.c.secondaryContainer
                        onClicked: modelData.invoke()
                    }
                }
            }
        }

        Button {
            id: close

            icon: "close"
            iconSize: 16
            implicitWidth: 24
            implicitHeight: 24
            onClicked: root.notification.dismiss()
        }
    }
}
