import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "lunafind"
    when: Theme.layout === "luna"
    dim: true

    content: FocusScope {
        id: scope

        property string query: ""
        property int index: 0
        property var files: []
        property bool pending: false
        property string problem: ""
        readonly property var programs: query.trim() ? Search.find(query, 8) : []
        readonly property var hits: programs.map(app => ({
                    kind: "app",
                    name: app.name,
                    detail: app.comment || app.id || "",
                    app
                })).concat(files)

        function search() {
            problem = "";
            const text = query.trim();
            if (text.length < 2 || Search.mode(text) !== "apps" || Search.answer(text)) {
                pending = false;
                files = [];
                scan.running = false;
                return;
            }
            if (scan.running) {
                wait.restart();
                return;
            }
            pending = true;
            scan.command = ["igris", "files", text, "8"];
            scan.running = true;
        }

        function openHit(hit) {
            if (!hit || Search.answer(query)) {
                Search.accept(query, null);
                return;
            }
            if (hit.kind === "app") {
                Search.launch(hit.app);
                return;
            }
            opener.command = ["igris", "open", hit.path];
            opener.running = true;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: {
            field.text = Panels.query;
            Panels.query = "";
            Panels.seeking = false;
            field.forceActiveFocus();
        }
        onHitsChanged: if (index >= hits.length)
            index = 0
        Keys.onEscapePressed: Panels.close()
        Keys.onUpPressed: if (hits.length > 0)
            index = (index + hits.length - 1) % hits.length
        Keys.onDownPressed: if (hits.length > 0)
            index = (index + 1) % hits.length
        Keys.onReturnPressed: openHit(hits[index])
        Keys.onEnterPressed: openHit(hits[index])

        Timer {
            id: wait

            interval: 280
            onTriggered: scope.search()
        }

        Process {
            id: scan

            stdout: StdioCollector {
                id: found
            }
            stderr: StdioCollector {
                id: scanErrors
            }
            onExited: code => {
                if (command[2] !== scope.query.trim())
                    return;
                scope.pending = false;
                if (code !== 0) {
                    scope.files = [];
                    scope.problem = scanErrors.text.trim() || "The search could not be completed";
                    return;
                }
                scope.files = found.text.split("\n").filter(line => line.includes("\t")).map(line => {
                    const parts = line.split("\t");
                    const path = parts.slice(1).join("\t");
                    return {
                        kind: "file",
                        name: path.split("/").pop(),
                        detail: path,
                        path
                    };
                });
            }
        }

        Process {
            id: opener

            stderr: StdioCollector {
                id: openErrors
            }
            onExited: code => {
                if (code === 0)
                    Panels.close();
                else
                    scope.problem = openErrors.text.trim() || "Could not open that item";
            }
        }

        LunaBox {
            title: "Search Results"
            boxWidth: 520
            boxHeight: 420

            Rectangle {
                id: fieldBox

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                height: 26
                color: "#ffffff"
                border.width: 1
                border.color: "#7f9db9"

                TextInput {
                    id: field

                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 6
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: Luna.ink
                    selectionColor: Luna.highlight
                    selectedTextColor: "#ffffff"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                    onTextChanged: {
                        scope.query = text;
                        scope.index = 0;
                        scope.files = [];
                        scope.pending = false;
                        wait.restart();
                    }
                    Keys.onUpPressed: scope.index = scope.hits.length === 0 ? 0 : (scope.index + scope.hits.length - 1) % scope.hits.length
                    Keys.onDownPressed: scope.index = scope.hits.length === 0 ? 0 : (scope.index + 1) % scope.hits.length
                    Keys.onReturnPressed: scope.openHit(scope.hits[scope.index])
                    Keys.onEnterPressed: scope.openHit(scope.hits[scope.index])
                }
            }

            Text {
                id: status

                anchors.top: fieldBox.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                text: scope.problem !== "" ? scope.problem : Search.answer(scope.query) ? Search.answer(scope.query) + "   •   Enter to copy" : scope.query.trim() === "" ? "Search programs and files, or type > for a command and ? for the web" : Search.mode(scope.query) === "run" ? "Press Enter to run" : Search.mode(scope.query) === "web" ? "Press Enter to search the web" : scope.pending ? "Searching..." : scope.hits.length === 0 ? "No items match this search" : scope.hits.length + " found"
                color: scope.problem !== "" ? "#7a1a1a" : Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                id: list

                anchors.top: status.bottom
                anchors.topMargin: 8
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                clip: true
                model: scope.hits
                currentIndex: scope.index
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index
                    width: list.width
                    height: 36
                    radius: 2
                    color: scope.index === index ? Luna.highlight : "transparent"

                    Text {
                        id: name

                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.top: parent.top
                        anchors.topMargin: 2
                        text: row.modelData.name
                        color: scope.index === row.index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    Text {
                        anchors.left: name.left
                        anchors.right: name.right
                        anchors.top: name.bottom
                        text: row.modelData.detail
                        color: scope.index === row.index ? "#e7f0ff" : "#3d5a86"
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Math.max(10, Luna.text - 1)
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            scope.index = row.index;
                            scope.openHit(row.modelData);
                        }
                    }
                }
            }
        }
    }
}
