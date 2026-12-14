import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import "../../lib/xp.js" as Xp

Overlay {
    name: "launcher"
    when: Theme.style === "xp"

    content: FocusScope {
        id: scope

        readonly property var pal: Xp.palette(Theme.mode, Settings.contrast, Theme.c)
        readonly property var leftData: Xp.frequentApps(Search.apps, Launches.counts, Settings.pinned, 2, 6)
        readonly property var tree: Xp.categorizeApps(Search.apps)
        readonly property var leftItems: leftData.pinned.concat(leftData.recent)
        property bool allPrograms: false
        property int programFolder: -1
        property int leftIndex: 0
        property int progIndex: 0
        property int subIndex: 0
        property int searchIndex: 0
        property bool searchActive: false
        property string query: ""
        readonly property bool searching: searchActive || query.trim() !== ""
        readonly property var searchResults: query.trim() !== "" ? Search.find(query, 12) : []
        readonly property string calcAnswer: Search.answer(query)
        readonly property var progEntries: tree.folders.map(f => ({ kind: "folder", folder: f })).concat(tree.loose.map(a => ({ kind: "app", app: a })))
        readonly property var subApps: programFolder >= 0 && programFolder < tree.folders.length ? tree.folders[programFolder].apps : []
        readonly property bool narrow: parent.width < 820

        readonly property var rightPrimary: [
            { name: "My Documents", icon: "folder", path: Places.home + "/Documents", bold: true },
            { name: "My Pictures", icon: "image", path: Places.home + "/Pictures", bold: true },
            { name: "My Music", icon: "music_note", path: Places.home + "/Music", bold: true },
            { name: "My Computer", icon: "computer", path: Places.home, bold: true }
        ]
        readonly property var rightSystem: [
            { name: "Control Panel", icon: "tune", run: () => Panels.settings("home") },
            { name: "Network Connections", icon: "lan", run: () => Panels.settings("network") },
            { name: "Printers and Faxes", icon: "print", run: () => Panels.settings("bluetooth/Printers & scanners") }
        ]
        readonly property var rightTools: [
            { name: "Help and Support", icon: "help", run: () => Panels.toggle("keys") },
            { name: "Search", icon: "search", run: () => scope.focusSearch() },
            { name: "Run...", icon: "open_in_new", run: () => Panels.toggle("run") }
        ]

        function focusSearch() {
            allPrograms = false;
            programFolder = -1;
            searchActive = true;
            searchInput.forceActiveFocus();
        }

        function openPlace(path) {
            Panels.close();
            Quickshell.execDetached(["igris", "reveal", path]);
        }

        function launchApp(entry) {
            if (!entry)
                return;
            Launches.record(entry.id);
            entry.execute();
            Panels.close();
        }

        function stepBack() {
            if (searching) {
                if (query !== "") {
                    query = "";
                    searchInput.text = "";
                    return;
                }
                searchActive = false;
                scope.forceActiveFocus();
                return;
            }
            if (programFolder >= 0) {
                programFolder = -1;
                subIndex = 0;
                return;
            }
            if (allPrograms) {
                allPrograms = false;
                return;
            }
            Panels.close();
        }

        focus: true
        Component.onCompleted: {
            if (Panels.query !== "" || Panels.seeking) {
                query = Panels.query;
                Panels.query = "";
                Panels.seeking = false;
                searchActive = true;
                searchInput.text = query;
                searchInput.forceActiveFocus();
            }
        }
        Keys.onEscapePressed: stepBack()
        Keys.onLeftPressed: {
            if (programFolder >= 0) {
                programFolder = -1;
                subIndex = 0;
            } else if (allPrograms) {
                allPrograms = false;
            }
        }
        Keys.onRightPressed: {
            if (searching)
                return;
            if (!allPrograms) {
                allPrograms = true;
                progIndex = 0;
                return;
            }
            if (programFolder < 0) {
                const entry = progEntries[progIndex];
                if (entry && entry.kind === "folder") {
                    programFolder = progIndex;
                    subIndex = 0;
                }
            }
        }
        Keys.onUpPressed: {
            if (searching) {
                searchIndex = Math.max(0, searchIndex - 1);
            } else if (programFolder >= 0) {
                subIndex = Math.max(0, subIndex - 1);
            } else if (allPrograms) {
                progIndex = Math.max(0, progIndex - 1);
            } else {
                leftIndex = Math.max(0, leftIndex - 1);
            }
        }
        Keys.onDownPressed: {
            if (searching) {
                searchIndex = Math.min(Math.max(0, searchResults.length - 1), searchIndex + 1);
            } else if (programFolder >= 0) {
                subIndex = Math.min(Math.max(0, subApps.length - 1), subIndex + 1);
            } else if (allPrograms) {
                progIndex = Math.min(Math.max(0, progEntries.length - 1), progIndex + 1);
            } else {
                leftIndex = Math.min(leftItems.length, leftIndex + 1);
            }
        }
        Keys.onReturnPressed: activateCurrent()
        Keys.onEnterPressed: activateCurrent()
        Keys.onPressed: event => {
            if (!searchInput.activeFocus && event.text.length === 1 && event.modifiers === Qt.NoModifier && event.key !== Qt.Key_Space && event.text.charCodeAt(0) >= 32) {
                focusSearch();
                searchInput.text = event.text;
                event.accepted = true;
            }
        }

        function activateCurrent() {
            if (searching) {
                Search.accept(query, searchResults[searchIndex]);
                return;
            }
            if (programFolder >= 0) {
                launchApp(subApps[subIndex]);
                return;
            }
            if (allPrograms) {
                const entry = progEntries[progIndex];
                if (!entry)
                    return;
                if (entry.kind === "folder") {
                    programFolder = progIndex;
                    subIndex = 0;
                } else {
                    launchApp(entry.app);
                }
                return;
            }
            if (leftIndex === leftItems.length) {
                allPrograms = true;
                progIndex = 0;
            } else {
                launchApp(leftItems[leftIndex]);
            }
        }

        Rectangle {
            id: startPanel

            x: -Theme.size.gap
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            anchors.bottomMargin: Theme.bottom ? -Theme.size.gap * 2 : 0
            anchors.top: Theme.bottom ? undefined : parent.top
            anchors.topMargin: Theme.bottom ? 0 : -Theme.size.gap * 2
            width: Math.min(parent.width + Theme.size.gap * 2, 412)
            height: Math.min(parent.height + Theme.size.gap * 2, 496)
            topLeftRadius: 8
            topRightRadius: 8
            color: scope.pal.headerLow
            border.width: 2
            border.color: scope.pal.headerLow
            clip: true

            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                id: header

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 60
                topLeftRadius: 6
                topRightRadius: 6
                gradient: Gradient {
                    GradientStop { position: 0.0; color: scope.pal.headerTop }
                    GradientStop { position: 0.45; color: scope.pal.headerMid }
                    GradientStop { position: 1.0; color: scope.pal.headerLow }
                }

                Row {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 10

                    Rectangle {
                        width: 46
                        height: 46
                        radius: 4
                        color: "#ffffff"
                        border.width: 1
                        border.color: "#1a428a"

                        Avatar {
                            anchors.centerIn: parent
                            size: 40
                            radius: 3
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Quickshell.env("USER") || "User"
                        color: scope.pal.headerText
                        font.family: Theme.font.sans
                        font.pixelSize: Math.round(16 * Theme.font.zoom)
                        font.bold: true
                        style: Text.Raised
                        styleColor: "#143574"
                    }
                }
            }

            Rectangle {
                id: orangeRule

                anchors.top: header.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: scope.pal.headerMid }
                    GradientStop { position: 0.25; color: scope.pal.orangeAccent }
                    GradientStop { position: 0.75; color: scope.pal.orangeAccent }
                    GradientStop { position: 1.0; color: scope.pal.headerMid }
                }
            }

            Item {
                id: body

                anchors.top: orangeRule.bottom
                anchors.bottom: footer.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 2
                anchors.rightMargin: 2

                Rectangle {
                    id: leftCol

                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    width: Math.round(parent.width * 0.53)
                    color: scope.pal.leftBg

                    Column {
                        id: searchBox

                        visible: scope.searching
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.margins: 8
                        spacing: 6

                        Rectangle {
                            width: parent.width
                            height: 28
                            radius: 2
                            color: scope.pal.inputBg
                            border.width: 1
                            border.color: scope.pal.selectBg

                            Icon {
                                id: sGlass

                                x: 6
                                anchors.verticalCenter: parent.verticalCenter
                                name: "search"
                                size: 15
                                color: scope.pal.leftSub
                            }

                            TextInput {
                                id: searchInput

                                anchors.left: sGlass.right
                                anchors.right: parent.right
                                anchors.leftMargin: 4
                                anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                clip: true
                                color: scope.pal.leftText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                                onTextChanged: {
                                    scope.query = text;
                                    scope.searchIndex = 0;
                                }
                                Keys.onEscapePressed: scope.stepBack()
                                Keys.onUpPressed: scope.searchIndex = Math.max(0, scope.searchIndex - 1)
                                Keys.onDownPressed: scope.searchIndex = Math.min(Math.max(0, scope.searchResults.length - 1), scope.searchIndex + 1)
                                Keys.onReturnPressed: Search.accept(text, scope.searchResults[scope.searchIndex])
                                Keys.onEnterPressed: Search.accept(text, scope.searchResults[scope.searchIndex])

                                Text {
                                    visible: searchInput.text === ""
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "Search programs..."
                                    color: scope.pal.leftSub
                                    font.family: Theme.font.sans
                                    font.pixelSize: Math.round(12 * Theme.font.zoom)
                                }
                            }
                        }

                        Rectangle {
                            visible: scope.calcAnswer !== ""
                            width: parent.width
                            height: 26
                            color: scope.pal.rightBg
                            border.width: 1
                            border.color: scope.pal.rightBorder

                            Text {
                                x: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "= " + scope.calcAnswer
                                color: scope.pal.rightText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                                font.bold: true
                            }
                        }
                    }

                    Flickable {
                        visible: scope.searching
                        anchors.top: searchBox.bottom
                        anchors.topMargin: 4
                        anchors.bottom: allProgramsBtn.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        contentHeight: searchList.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: searchList

                            width: parent.width
                            spacing: 1

                            Text {
                                visible: scope.query.trim() !== "" && scope.searchResults.length === 0 && scope.calcAnswer === ""
                                width: parent.width - 16
                                x: 8
                                topPadding: 12
                                text: "No matching items found."
                                color: scope.pal.leftSub
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                            }

                            Repeater {
                                model: scope.searchResults

                                Rectangle {
                                    id: sRow

                                    required property var modelData
                                    required property int index
                                    readonly property bool hi: scope.searchIndex === index || sHit.containsMouse

                                    width: parent.width - 8
                                    x: 4
                                    height: 30
                                    color: hi ? scope.pal.selectBg : "transparent"

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: 6
                                        anchors.rightMargin: 6
                                        spacing: 8

                                        IconImage {
                                            visible: !sRow.modelData.glyph && !sRow.modelData.emoji
                                            anchors.verticalCenter: parent.verticalCenter
                                            implicitSize: 20
                                            asynchronous: true
                                            source: visible ? Quickshell.iconPath(sRow.modelData.icon ?? "", "application-x-executable") : ""
                                        }

                                        Icon {
                                            visible: !!sRow.modelData.glyph
                                            anchors.verticalCenter: parent.verticalCenter
                                            name: sRow.modelData.glyph ?? "apps"
                                            size: 18
                                            color: sRow.hi ? scope.pal.selectText : scope.pal.selectBg
                                        }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width - 30
                                            text: sRow.modelData.emoji ? sRow.modelData.emoji + "  " + sRow.modelData.name : sRow.modelData.name
                                            elide: Text.ElideRight
                                            color: sRow.hi ? scope.pal.selectText : scope.pal.leftText
                                            font.family: Theme.font.sans
                                            font.pixelSize: Math.round(12 * Theme.font.zoom)
                                        }
                                    }

                                    MouseArea {
                                        id: sHit

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onEntered: scope.searchIndex = sRow.index
                                        onClicked: Search.launch(sRow.modelData)
                                    }
                                }
                            }
                        }
                    }

                    Column {
                        visible: !scope.searching
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        anchors.bottom: allProgramsBtn.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        spacing: 2

                        Repeater {
                            model: scope.leftData.pinned

                            Rectangle {
                                id: pinRow

                                required property var modelData
                                required property int index
                                readonly property bool hi: !scope.allPrograms && scope.leftIndex === index || pinHit.containsMouse

                                width: parent.width
                                height: 40
                                color: hi ? scope.pal.selectBg : "transparent"

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 8

                                    IconImage {
                                        anchors.verticalCenter: parent.verticalCenter
                                        implicitSize: 28
                                        asynchronous: true
                                        source: Quickshell.iconPath(pinRow.modelData.icon, "application-x-executable")
                                    }

                                    Column {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 36

                                        Text {
                                            width: parent.width
                                            text: pinRow.modelData.name
                                            elide: Text.ElideRight
                                            color: pinRow.hi ? scope.pal.selectText : scope.pal.leftText
                                            font.family: Theme.font.sans
                                            font.pixelSize: Math.round(12 * Theme.font.zoom)
                                            font.bold: true
                                        }

                                        Text {
                                            visible: (pinRow.modelData.genericName ?? "") !== ""
                                            width: parent.width
                                            text: pinRow.modelData.genericName ?? ""
                                            elide: Text.ElideRight
                                            color: pinRow.hi ? Qt.rgba(1, 1, 1, 0.85) : scope.pal.leftSub
                                            font.family: Theme.font.sans
                                            font.pixelSize: Math.round(10 * Theme.font.zoom)
                                        }
                                    }
                                }

                                MouseArea {
                                    id: pinHit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: {
                                        scope.leftIndex = pinRow.index;
                                        scope.allPrograms = false;
                                        scope.programFolder = -1;
                                    }
                                    onClicked: scope.launchApp(pinRow.modelData)
                                }
                            }
                        }

                        Rectangle {
                            visible: scope.leftData.pinned.length > 0 && scope.leftData.recent.length > 0
                            width: parent.width - 12
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 1
                            color: scope.pal.divider
                        }

                        Repeater {
                            model: scope.leftData.recent

                            Rectangle {
                                id: recRow

                                required property var modelData
                                required property int index
                                readonly property int itemIdx: scope.leftData.pinned.length + index
                                readonly property bool hi: !scope.allPrograms && scope.leftIndex === itemIdx || recHit.containsMouse

                                width: parent.width
                                height: 34
                                color: hi ? scope.pal.selectBg : "transparent"

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 8

                                    IconImage {
                                        anchors.verticalCenter: parent.verticalCenter
                                        implicitSize: 24
                                        asynchronous: true
                                        source: Quickshell.iconPath(recRow.modelData.icon, "application-x-executable")
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 32
                                        text: recRow.modelData.name
                                        elide: Text.ElideRight
                                        color: recRow.hi ? scope.pal.selectText : scope.pal.leftText
                                        font.family: Theme.font.sans
                                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                                    }
                                }

                                MouseArea {
                                    id: recHit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onEntered: {
                                        scope.leftIndex = recRow.itemIdx;
                                        scope.allPrograms = false;
                                        scope.programFolder = -1;
                                    }
                                    onClicked: scope.launchApp(recRow.modelData)
                                }
                            }
                        }

                        Text {
                            visible: scope.leftItems.length === 0
                            width: parent.width
                            topPadding: 14
                            horizontalAlignment: Text.AlignHCenter
                            text: "No applications installed"
                            color: scope.pal.leftSub
                            font.family: Theme.font.sans
                            font.pixelSize: Math.round(12 * Theme.font.zoom)
                        }
                    }

                    Rectangle {
                        id: allProgramsBtn

                        readonly property bool hi: scope.allPrograms || (!scope.searching && scope.leftIndex === scope.leftItems.length) || apHit.containsMouse

                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 6
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: 6
                        anchors.rightMargin: 6
                        height: 34
                        color: hi ? scope.pal.selectBg : "transparent"

                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.leftMargin: 4
                            anchors.rightMargin: 4
                            height: 1
                            color: scope.pal.divider
                            visible: !allProgramsBtn.hi
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 8

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "All Programs"
                                color: allProgramsBtn.hi ? scope.pal.selectText : scope.pal.leftText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                                font.bold: true
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 18
                                height: 18
                                radius: 9
                                color: "#3b9d3b"
                                border.width: 1
                                border.color: "#ffffff"

                                Text {
                                    anchors.centerIn: parent
                                    text: "▸"
                                    color: "#ffffff"
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }

                        MouseArea {
                            id: apHit

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: {
                                scope.leftIndex = scope.leftItems.length;
                                if (!scope.searching) {
                                    scope.allPrograms = true;
                                    scope.progIndex = 0;
                                }
                            }
                            onClicked: {
                                scope.searchActive = false;
                                scope.query = "";
                                searchInput.text = "";
                                scope.allPrograms = !scope.allPrograms;
                                scope.programFolder = -1;
                                scope.progIndex = 0;
                            }
                        }
                    }
                }

                Rectangle {
                    id: colSplit

                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: leftCol.right
                    width: 1
                    color: scope.pal.rightBorder
                }

                Rectangle {
                    id: rightCol

                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.left: colSplit.right
                    anchors.right: parent.right
                    color: scope.pal.rightBg

                    Column {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 3

                        Repeater {
                            model: scope.rightPrimary

                            Rectangle {
                                id: placeRow

                                required property var modelData

                                width: parent.width
                                height: 30
                                color: placeHit.containsMouse ? scope.pal.selectBg : "transparent"

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 8

                                    Icon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: placeRow.modelData.icon
                                        size: 18
                                        fill: 1
                                        color: placeHit.containsMouse ? scope.pal.selectText : "#d69d27"
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 28
                                        text: placeRow.modelData.name
                                        elide: Text.ElideRight
                                        color: placeHit.containsMouse ? scope.pal.selectText : scope.pal.rightText
                                        font.family: Theme.font.sans
                                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                                        font.bold: true
                                    }
                                }

                                MouseArea {
                                    id: placeHit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: scope.openPlace(placeRow.modelData.path)
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width - 8
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 1
                            color: scope.pal.rightBorder
                        }

                        Repeater {
                            model: scope.rightSystem

                            Rectangle {
                                id: sysRow

                                required property var modelData

                                width: parent.width
                                height: 28
                                color: sysHit.containsMouse ? scope.pal.selectBg : "transparent"

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 8

                                    Icon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: sysRow.modelData.icon
                                        size: 17
                                        color: sysHit.containsMouse ? scope.pal.selectText : scope.pal.selectBg
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 28
                                        text: sysRow.modelData.name
                                        elide: Text.ElideRight
                                        color: sysHit.containsMouse ? scope.pal.selectText : scope.pal.rightText
                                        font.family: Theme.font.sans
                                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                                    }
                                }

                                MouseArea {
                                    id: sysHit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: sysRow.modelData.run()
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width - 8
                            anchors.horizontalCenter: parent.horizontalCenter
                            height: 1
                            color: scope.pal.rightBorder
                        }

                        Repeater {
                            model: scope.rightTools

                            Rectangle {
                                id: toolRow

                                required property var modelData

                                width: parent.width
                                height: 28
                                color: toolHit.containsMouse ? scope.pal.selectBg : "transparent"

                                Row {
                                    anchors.fill: parent
                                    anchors.leftMargin: 6
                                    anchors.rightMargin: 6
                                    spacing: 8

                                    Icon {
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: toolRow.modelData.icon
                                        size: 17
                                        color: toolHit.containsMouse ? scope.pal.selectText : scope.pal.selectBg
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 28
                                        text: toolRow.modelData.name
                                        elide: Text.ElideRight
                                        color: toolHit.containsMouse ? scope.pal.selectText : scope.pal.rightText
                                        font.family: Theme.font.sans
                                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                                    }
                                }

                                MouseArea {
                                    id: toolHit

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: toolRow.modelData.run()
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: footer

                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 44
                gradient: Gradient {
                    GradientStop { position: 0.0; color: scope.pal.headerTop }
                    GradientStop { position: 0.35; color: scope.pal.headerMid }
                    GradientStop { position: 1.0; color: scope.pal.headerLow }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 14

                    Item {
                        width: logoffRow.implicitWidth
                        height: logoffRow.implicitHeight
                        anchors.verticalCenter: parent.verticalCenter

                        Row {
                            id: logoffRow

                            spacing: 6

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24
                                height: 24
                                radius: 3
                                color: logoffHit.containsMouse ? "#f5b83d" : "#e3a120"
                                border.width: 1
                                border.color: "#ffffff"

                                Icon {
                                    anchors.centerIn: parent
                                    name: "logout"
                                    size: 15
                                    color: "#ffffff"
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Log Off"
                                color: scope.pal.headerText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                                font.underline: logoffHit.containsMouse
                            }
                        }

                        MouseArea {
                            id: logoffHit

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Panels.target = "logoff";
                                Panels.toggle("session");
                            }
                        }
                    }

                    Item {
                        width: turnoffRow.implicitWidth
                        height: turnoffRow.implicitHeight
                        anchors.verticalCenter: parent.verticalCenter

                        Row {
                            id: turnoffRow

                            spacing: 6

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: 24
                                height: 24
                                radius: 3
                                color: turnoffHit.containsMouse ? "#ee5b41" : "#d84327"
                                border.width: 1
                                border.color: "#ffffff"

                                Icon {
                                    anchors.centerIn: parent
                                    name: "power_settings_new"
                                    size: 15
                                    color: "#ffffff"
                                }
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Turn Off Computer"
                                color: scope.pal.headerText
                                font.family: Theme.font.sans
                                font.pixelSize: Math.round(12 * Theme.font.zoom)
                                font.underline: turnoffHit.containsMouse
                            }
                        }

                        MouseArea {
                            id: turnoffHit

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                Panels.target = "shutdown";
                                Panels.toggle("session");
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: allProgramsFlyout

            visible: scope.allPrograms && !scope.searching
            x: scope.narrow ? startPanel.x + 12 : startPanel.x + startPanel.width - 2
            y: Math.max(0, startPanel.y + startPanel.height - height - 44)
            width: Math.min(232, parent.width - x - 4)
            height: Math.min(startPanel.height - 44, Math.max(80, progCol.implicitHeight + 12))
            color: scope.pal.menuBg
            border.width: 1
            border.color: scope.pal.menuBorder

            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 4
                color: scope.pal.menuStripe
            }

            Flickable {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 3
                anchors.topMargin: 5
                anchors.bottomMargin: 5
                contentHeight: progCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: progCol

                    width: parent.width
                    spacing: 1

                    Text {
                        visible: scope.progEntries.length === 0
                        width: parent.width
                        topPadding: 12
                        horizontalAlignment: Text.AlignHCenter
                        text: "Empty"
                        color: scope.pal.leftSub
                        font.family: Theme.font.sans
                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                    }

                    Repeater {
                        model: scope.progEntries

                        Rectangle {
                            id: pRow

                            required property var modelData
                            required property int index
                            readonly property bool isFolder: modelData.kind === "folder"
                            readonly property bool hi: scope.programFolder === index || (scope.programFolder < 0 && scope.progIndex === index) || pHit.containsMouse

                            width: parent.width
                            height: 26
                            color: hi ? scope.pal.selectBg : "transparent"

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                spacing: 8

                                Icon {
                                    visible: pRow.isFolder
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "folder"
                                    size: 16
                                    fill: 1
                                    color: pRow.hi ? scope.pal.selectText : "#d69d27"
                                }

                                IconImage {
                                    visible: !pRow.isFolder
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 16
                                    asynchronous: true
                                    source: visible ? Quickshell.iconPath(pRow.modelData.app.icon, "application-x-executable") : ""
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 24 - (pRow.isFolder ? 14 : 0)
                                    text: pRow.isFolder ? pRow.modelData.folder.name : pRow.modelData.app.name
                                    elide: Text.ElideRight
                                    color: pRow.hi ? scope.pal.selectText : scope.pal.leftText
                                    font.family: Theme.font.sans
                                    font.pixelSize: Math.round(12 * Theme.font.zoom)
                                }

                                Text {
                                    visible: pRow.isFolder
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "▸"
                                    color: pRow.hi ? scope.pal.selectText : scope.pal.leftSub
                                    font.pixelSize: 11
                                }
                            }

                            MouseArea {
                                id: pHit

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: {
                                    scope.progIndex = pRow.index;
                                    scope.programFolder = pRow.isFolder ? pRow.index : -1;
                                    scope.subIndex = 0;
                                }
                                onClicked: {
                                    if (pRow.isFolder) {
                                        scope.programFolder = pRow.index;
                                        scope.subIndex = 0;
                                    } else {
                                        scope.launchApp(pRow.modelData.app);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            id: subMenuFlyout

            visible: scope.allPrograms && !scope.searching && scope.programFolder >= 0
            x: Math.min(parent.width - width - 4, allProgramsFlyout.x + allProgramsFlyout.width - 1)
            y: Math.max(0, Math.min(parent.height - height - 4, allProgramsFlyout.y + scope.programFolder * 27))
            width: Math.min(238, Math.max(160, parent.width - allProgramsFlyout.x - 40))
            height: Math.min(startPanel.height - 44, Math.max(40, subCol.implicitHeight + 12))
            color: scope.pal.menuBg
            border.width: 1
            border.color: scope.pal.menuBorder

            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 3
                color: scope.pal.menuStripe
            }

            Flickable {
                anchors.fill: parent
                anchors.leftMargin: 5
                anchors.rightMargin: 3
                anchors.topMargin: 5
                anchors.bottomMargin: 5
                contentHeight: subCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: subCol

                    width: parent.width
                    spacing: 1

                    Repeater {
                        model: scope.subApps

                        Rectangle {
                            id: subRow

                            required property var modelData
                            required property int index
                            readonly property bool hi: scope.subIndex === index || subHit.containsMouse

                            width: parent.width
                            height: 26
                            color: hi ? scope.pal.selectBg : "transparent"

                            Row {
                                anchors.fill: parent
                                anchors.leftMargin: 6
                                anchors.rightMargin: 6
                                spacing: 8

                                IconImage {
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 16
                                    asynchronous: true
                                    source: Quickshell.iconPath(subRow.modelData.icon, "application-x-executable")
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 26
                                    text: subRow.modelData.name
                                    elide: Text.ElideRight
                                    color: subRow.hi ? scope.pal.selectText : scope.pal.leftText
                                    font.family: Theme.font.sans
                                    font.pixelSize: Math.round(12 * Theme.font.zoom)
                                }
                            }

                            MouseArea {
                                id: subHit

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: scope.subIndex = subRow.index
                                onClicked: scope.launchApp(subRow.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
