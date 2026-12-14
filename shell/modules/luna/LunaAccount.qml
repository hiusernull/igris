import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunaaccount"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property string user: ""
        property string person: ""
        property string host: ""
        property bool admin: false
        property string problem: ""

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: Panels.close()

        Process {
            command: ["igris", "account"]
            running: true
            stdout: StdioCollector {
                id: out
            }
            stderr: StdioCollector {
                id: errors
            }
            onExited: code => {
                if (code !== 0) {
                    scope.problem = errors.text.trim() || "Could not read the account";
                    return;
                }
                try {
                    const data = JSON.parse(out.text);
                    scope.user = data.user || "";
                    scope.person = data.name || data.user || "";
                    scope.host = data.host || "";
                    scope.admin = !!data.admin;
                    scope.problem = "";
                } catch (e) {
                    scope.problem = "Could not read the account";
                }
            }
        }

        LunaBox {
            title: "User Accounts"
            boxWidth: 420
            boxHeight: 230

            Text {
                id: name

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                text: scope.person || "Account"
                color: Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text + 3
                font.bold: true
            }

            Text {
                id: rows

                anchors.top: name.bottom
                anchors.topMargin: 12
                anchors.left: parent.left
                anchors.right: parent.right
                text: "User name: " + (scope.user || "—") + "\nComputer: " + (scope.host || "—") + "\nAccount type: " + (scope.admin ? "Computer administrator" : "Limited account")
                color: Luna.ink
                font.family: Luna.face
                font.pixelSize: Luna.text
                lineHeight: 1.35
            }

            Text {
                anchors.top: rows.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                text: scope.problem !== "" ? scope.problem : "The picture on the Start menu is the account picture."
                color: scope.problem !== "" ? "#7a1a1a" : "#3d5a86"
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            LunaButton {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                label: "Account Settings"
                onClicked: Panels.settings("accounts")
            }

            LunaButton {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                label: "Close"
                onClicked: Panels.close()
            }
        }
    }
}
