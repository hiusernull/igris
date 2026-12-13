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
                    width: 420
                    height: column.implicitHeight + Theme.size.pad * 2

                    Column {
                        id: column

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: Theme.size.pad
                        spacing: 12

                        Row {
                            spacing: 12

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "admin_panel_settings"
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

                        Rectangle {
                            width: parent.width
                            height: 44
                            radius: Theme.size.round
                            color: Theme.c.surfaceContainerHigh
                            border.width: window.flow?.supplementaryIsError ? 2 : 0
                            border.color: Theme.c.error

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
                                font.pixelSize: Theme.font.title
                                clip: true
                                Keys.onReturnPressed: submit.clicked()
                                Keys.onEnterPressed: submit.clicked()

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: !secret.text
                                    text: (window.flow?.inputPrompt ?? "").replace(/:\s*$/, "") || "Password"
                                    color: Theme.c.onSurfaceVariant
                                    font.pixelSize: Theme.font.title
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
