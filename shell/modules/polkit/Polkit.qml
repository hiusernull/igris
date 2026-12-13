import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import Quickshell.Services.Polkit
import qs.theme
import qs.components

Scope {
    id: root

    PolkitAgent {
        id: agent
    }

    LazyLoader {
        active: agent.isActive

        PanelWindow {
            id: window

            readonly property var flow: agent.flow

            screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            color: Theme.alpha(Theme.c.scrim, 0.45)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-polkit"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            FocusScope {
                anchors.fill: parent
                focus: true
                Keys.onEscapePressed: window.flow?.cancelAuthenticationRequest()

                Panel {
                    anchors.centerIn: parent
                    width: Theme.fluent ? 456 : 420
                    height: column.implicitHeight + Theme.size.pad * 2 + (Theme.fluent ? 92 : 0)

                    Rectangle {
                        visible: Theme.fluent
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 1
                        height: 80
                        color: Theme.alpha(Theme.c.onSurface, 0.04)
                        bottomLeftRadius: Theme.size.overlay
                        bottomRightRadius: Theme.size.overlay

                        Rectangle {
                            width: parent.width
                            height: 1
                            color: Theme.stroke
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 8

                            Button {
                                width: 200
                                implicitHeight: 34
                                text: "Yes"
                                active: true
                                onClicked: submit.clicked()
                            }

                            Button {
                                width: 200
                                implicitHeight: 34
                                text: "No"
                                color: Theme.alpha(Theme.c.onSurface, 0.08)
                                onClicked: window.flow?.cancelAuthenticationRequest()
                            }
                        }
                    }

                    Column {
                        id: column

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Theme.size.pad
                        spacing: 12

                        Label {
                            visible: Theme.fluent
                            text: "User Account Control"
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }

                        Label {
                            visible: Theme.fluent
                            width: parent.width
                            text: "Do you want to allow this app to make changes to your device?"
                            wrapMode: Text.Wrap
                            font.pixelSize: 20
                            font.weight: Font.DemiBold
                        }

                        Row {
                            visible: !Theme.fluent
                            spacing: 12

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "admin_panel_settings"
                                size: 32
                                color: Theme.c.primary
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter

                                Label {
                                    text: "Authentication required"
                                    font.weight: Font.DemiBold
                                    font.pixelSize: Theme.font.title
                                }

                                Label {
                                    text: window.flow?.selectedIdentity?.displayName ?? ""
                                    color: Theme.c.onSurfaceVariant
                                    font.pixelSize: Theme.font.small
                                    visible: text !== ""
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: window.flow?.message ?? ""
                            color: Theme.c.onSurface
                            font.family: Theme.font.sans
                            font.pixelSize: Theme.font.body
                            wrapMode: Text.Wrap
                        }

                        Row {
                            visible: Theme.fluent
                            spacing: 12

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                name: "shield_person"
                                size: 28
                                fill: 1
                                color: Theme.c.primary
                            }

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "To continue, enter the password for " + (window.flow?.selectedIdentity?.displayName || "an administrator")
                                color: Theme.c.onSurfaceVariant
                            }
                        }

                        Rectangle {
                            width: parent.width
                            height: Theme.fluent ? 36 : 44
                            radius: Theme.fluent ? Theme.size.control : Theme.size.round
                            color: Theme.fluent ? Theme.alpha(Theme.c.onSurface, 0.05) : Theme.c.surfaceContainerHigh
                            border.width: window.flow?.supplementaryIsError ? 2 : Theme.fluent ? 1 : 0
                            border.color: window.flow?.supplementaryIsError ? Theme.c.error : Theme.stroke

                            Rectangle {
                                visible: Theme.fluent
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: parent.width - 2
                                height: secret.activeFocus ? 2 : 1
                                color: secret.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
                            }

                            TextInput {
                                id: secret

                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 16
                                verticalAlignment: TextInput.AlignVCenter
                                focus: true
                                enabled: window.flow?.isResponseRequired ?? false
                                echoMode: window.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                                color: Theme.c.onSurface
                                font.family: Theme.font.sans
                                font.pixelSize: Theme.fluent ? Theme.font.body : Theme.font.title
                                clip: true
                                Keys.onReturnPressed: submit.clicked()
                                Keys.onEnterPressed: submit.clicked()

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: !secret.text
                                    text: (window.flow?.inputPrompt ?? "").replace(/:\s*$/, "") || "Password"
                                    color: Theme.c.onSurfaceVariant
                                    font.pixelSize: Theme.fluent ? Theme.font.body : Theme.font.title
                                }
                            }
                        }

                        Label {
                            width: parent.width
                            visible: text !== ""
                            text: window.flow?.supplementaryMessage ?? ""
                            color: window.flow?.supplementaryIsError ? Theme.c.error : Theme.c.onSurfaceVariant
                            font.pixelSize: Theme.font.small
                        }

                        Row {
                            visible: !Theme.fluent
                            anchors.right: parent.right
                            spacing: 6

                            Button {
                                text: "Cancel"
                                onClicked: window.flow?.cancelAuthenticationRequest()
                            }

                            Button {
                                id: submit

                                icon: "check"
                                text: "Authenticate"
                                active: secret.text !== ""
                                onClicked: {
                                    if (!window.flow?.isResponseRequired || secret.text === "")
                                        return;
                                    window.flow.submit(secret.text);
                                    secret.text = "";
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
