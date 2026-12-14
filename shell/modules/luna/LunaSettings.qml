import QtQuick
import qs.services

Item {
    id: root

    required property var host
    property alias viewport: canvas
    readonly property bool narrow: width < 790
    readonly property bool compact: width < 530 || width < Luna.text * 40
    readonly property string section: host.current?.name ?? "Control Panel"
    readonly property string title: host.sub || section
    readonly property string location: "Control Panel  \\  " + section + (host.sub ? "  \\  " + host.sub : "")
    property bool pinned: true
    property bool floating: false
    property bool navigating: false
    property var forwardPaths: []

    anchors.fill: parent

    function artwork(key) {
        return ({
            home: "preferences-system", multitasking: "computer", clipboard: "text-x-generic",
            network: "network-workgroup", bluetooth: "network-wired", sound: "audio-volume-high",
            themes: "preferences-desktop-theme", personalization: "folder-pictures", display: "computer",
            accounts: "avatar-default", time: "x-office-calendar", power: "computer",
            notifications: "folder-recent", apps: "folder", weather: "preferences-desktop-theme",
            storage: "folder-documents", access: "avatar-default", privacy: "preferences-system",
            update: "network-workgroup", about: "help-browser"
        })[key.split("/")[0]] ?? "preferences-system";
    }

    function showPane(show) {
        if (narrow)
            floating = show;
        else
            pinned = show;
    }

    function focusSearch() {
        showPane(true);
        search.forceActiveFocus();
        search.selectAll();
    }

    function focusList() {
        showPane(true);
        list.forceActiveFocus();
        reveal();
    }

    function reveal() {
        if (!list.count)
            return;
        const current = host.query ? 0 : host.shown.findIndex(item => item.key === host.page);
        list.currentIndex = Math.max(0, current);
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    function clearSearch() {
        search.clear();
        host.query = "";
    }

    function selectPage(key) {
        clearSearch();
        floating = false;
        host.visit(key);
        host.forceActiveFocus();
        reveal();
    }

    function choose() {
        const item = host.shown[list.currentIndex];
        if (item)
            selectPage(item.key);
    }

    function back() {
        if (!host.canGoBack)
            return;
        const old = host.path;
        clearSearch();
        navigating = true;
        host.back();
        navigating = false;
        if (host.path !== old)
            forwardPaths = forwardPaths.concat([old]).slice(-40);
        floating = false;
        host.forceActiveFocus();
    }

    function forward() {
        if (!forwardPaths.length)
            return;
        const key = forwardPaths[forwardPaths.length - 1];
        forwardPaths = forwardPaths.slice(0, -1);
        navigating = true;
        selectPage(key);
        navigating = false;
    }

    function leavePane() {
        if (host.query || search.text) {
            clearSearch();
            reveal();
        } else {
            floating = false;
            host.forceActiveFocus();
        }
    }

    function move(by) {
        if (!list.count)
            return;
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + by));
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    function up() {
        if (host.sub || host.parentPage)
            selectPage(host.sub ? host.page : host.parentPage.key);
        else
            Panels.toggle("lunapanel");
    }

    Connections {
        target: root.host

        function onShownChanged() {
            Qt.callLater(root.reveal);
        }

        function onPathChanged() {
            if (!root.navigating)
                root.forwardPaths = [];
            Qt.callLater(root.reveal);
        }
    }

    Component.onCompleted: Qt.callLater(reveal)
    onNarrowChanged: floating = false
    Keys.onPressed: event => {
        if (event.key === Qt.Key_Left && (event.modifiers & Qt.AltModifier))
            root.back();
        else if (event.key === Qt.Key_Right && (event.modifiers & Qt.AltModifier))
            root.forward();
        else if (event.key === Qt.Key_Up && (event.modifiers & Qt.AltModifier))
            root.up();
        else if (event.key === Qt.Key_F3 || (event.key === Qt.Key_F && (event.modifiers & Qt.ControlModifier)))
            root.focusSearch();
        else if (event.key === Qt.Key_F6)
            root.focusList();
        else
            return;
        event.accepted = true;
    }

    Rectangle {
        anchors.fill: parent
        topLeftRadius: root.host.max ? 0 : 7
        topRightRadius: topLeftRadius
        color: "#0055e5"
        border.color: "#0037af"

        MouseArea {
            anchors.fill: parent
        }
    }

    LunaTitle {
        id: caption

        width: parent.width
        maximized: root.host.max
        title: root.title + " - Control Panel"
        onMinimize: Panels.minimize("preferences", { path: root.host.path, history: root.host.history, max: root.host.max })
        onToggle: root.host.max = !root.host.max
        onClose: Panels.close()
    }

    Rectangle {
        id: frame

        anchors.fill: parent
        anchors.margins: root.host.max ? 0 : 3
        anchors.topMargin: caption.height
        color: "#ece9d8"
        clip: true

        Rectangle {
            id: toolbar

            anchors.left: parent.left
            anchors.right: parent.right
            height: Math.max(36, Luna.text + 18)
            gradient: Gradient {
                GradientStop { position: 0; color: "#fffffb" }
                GradientStop { position: 0.08; color: "#f5f4ee" }
                GradientStop { position: 0.96; color: "#ece9d8" }
                GradientStop { position: 1; color: "#c1bfae" }
            }

            Row {
                x: 5
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1

                LunaTool {
                    label: "Back"
                    direction: -1
                    compact: root.compact
                    enabled: root.host.canGoBack
                    onClicked: root.back()
                }

                LunaTool {
                    label: "Forward"
                    direction: 1
                    compact: true
                    enabled: root.forwardPaths.length > 0
                    onClicked: root.forward()
                }

                LunaTool {
                    label: "Up"
                    icon: "folder"
                    compact: true
                    onClicked: root.up()

                    Text {
                        x: 15
                        y: 3
                        text: "↑"
                        font.pixelSize: 19
                        font.bold: true
                        font.family: Luna.face
                        color: "#25830a"
                        style: Text.Outline
                        styleColor: "white"
                    }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 1
                    height: 23
                    color: "#bab8a9"
                }

                LunaTool {
                    label: "Search"
                    icon: "system-search"
                    chosen: search.activeFocus
                    compact: root.compact
                    onClicked: root.focusSearch()
                }

                LunaTool {
                    label: "Folders"
                    icon: "folder-documents"
                    chosen: pane.visible
                    compact: root.compact
                    onClicked: {
                        root.showPane(!pane.visible);
                        if (pane.visible)
                            root.focusList();
                        else
                            root.host.forceActiveFocus();
                    }
                }

                LunaTool {
                    label: "Control Panel"
                    icon: "preferences-system"
                    compact: root.compact
                    onClicked: Panels.toggle("lunapanel")
                }
            }

            LunaTool {
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                label: "Help"
                icon: "help-browser"
                compact: root.compact
                onClicked: Panels.toggle("keys")
            }
        }

        Rectangle {
            id: address

            anchors.top: toolbar.bottom
            width: parent.width
            height: Math.max(27, Luna.text + 12)
            color: "#ece9d8"

            Text {
                id: addressLabel

                x: 8
                anchors.verticalCenter: parent.verticalCenter
                text: "Address"
                font.family: Luna.face
                font.pixelSize: Luna.text
                color: "#34342d"
            }

            Rectangle {
                anchors.left: addressLabel.right
                anchors.leftMargin: 8
                anchors.right: parent.right
                anchors.rightMargin: 4
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: 3
                anchors.bottomMargin: 3
                color: "white"
                border.color: "#7f9db9"

                LunaIcon {
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    size: 16
                    name: root.artwork(root.host.page)
                }

                Text {
                    x: 24
                    width: parent.width - 48
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.location
                    textFormat: Text.PlainText
                    elide: Text.ElideMiddle
                    color: "black"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 2
                    anchors.verticalCenter: parent.verticalCenter
                    height: parent.height - 4
                    width: 18
                    radius: 2
                    color: addressHit.containsMouse ? "#b3d2fc" : "#dceaff"
                    border.color: "#9bbbea"

                    Text {
                        anchors.centerIn: parent
                        text: "▼"
                        color: "#204780"
                        font.pixelSize: 10
                    }
                }

                MouseArea {
                    id: addressHit

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.focusList()
                }
            }
        }

        Rectangle {
            id: page

            anchors.left: parent.left
            anchors.leftMargin: pane.visible && !root.narrow ? pane.width : 0
            anchors.right: parent.right
            anchors.top: address.bottom
            anchors.bottom: parent.bottom
            color: "#ffffff"
            border.color: "#919b9c"

            Rectangle {
                id: heading

                x: 1
                y: 1
                width: parent.width - 2
                height: Math.max(43, Luna.text + 25)
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#f1f5ff" }
                    GradientStop { position: 1; color: "#ffffff" }
                }

                LunaIcon {
                    x: 11
                    anchors.verticalCenter: parent.verticalCenter
                    size: 30
                    name: root.artwork(root.host.page)
                }

                Text {
                    x: 51
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x - 8
                    text: root.title
                    textFormat: Text.PlainText
                    color: "#003399"
                    elide: Text.ElideRight
                    font.bold: true
                    font.family: Luna.face
                    font.pixelSize: Luna.text + 6
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 1
                    color: "#d2dbef"
                }
            }

            Item {
                id: canvas

                anchors.fill: parent
                anchors.margins: root.compact ? 6 : 12
                anchors.topMargin: heading.height + 9
                clip: true
            }
        }

        MouseArea {
            anchors.fill: page
            visible: pane.visible && root.narrow
            onClicked: {
                root.floating = false;
                root.host.forceActiveFocus();
            }
        }

        Rectangle {
            id: pane

            anchors.top: address.bottom
            anchors.bottom: parent.bottom
            width: Math.min(parent.width, Math.max(201, Luna.text * 17))
            visible: root.narrow ? root.floating : root.pinned
            gradient: Gradient {
                GradientStop { position: 0; color: "#7ba2e7" }
                GradientStop { position: 1; color: "#6375d6" }
            }

            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                id: card

                anchors.fill: parent
                anchors.margins: 10
                radius: 4
                color: "#d6dff7"
                border.color: "#f1f5ff"

                Rectangle {
                    id: header

                    x: 1
                    y: 1
                    width: parent.width - 2
                    height: Math.max(25, Luna.text + 12)
                    radius: 3
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#ffffff" }
                        GradientStop { position: 1; color: "#c6d8fa" }
                    }

                    Text {
                        x: 9
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#2056aa"
                        text: root.host.query ? "Search Results" : "Control Panel"
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                        font.bold: true
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 5
                        anchors.verticalCenter: parent.verticalCenter
                        width: 17
                        height: 17
                        radius: 9
                        border.color: "#9fbbed"
                        color: closePane.containsMouse ? "#e6efff" : "#ffffff"

                        Text {
                            anchors.centerIn: parent
                            text: "«"
                            font.family: Luna.face
                            font.pixelSize: 14
                            font.bold: true
                            color: "#2056aa"
                        }

                        MouseArea {
                            id: closePane

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                root.showPane(false);
                                root.host.forceActiveFocus();
                            }
                        }
                    }
                }

                Rectangle {
                    id: field

                    anchors.top: header.bottom
                    anchors.topMargin: 7
                    x: 7
                    width: parent.width - 14
                    height: Math.max(23, Luna.text + 9)
                    color: "white"
                    border.color: search.activeFocus ? "#316ac5" : "#7f9db9"

                    TextInput {
                        id: search

                        anchors.fill: parent
                        anchors.leftMargin: 5
                        anchors.rightMargin: 22
                        verticalAlignment: TextInput.AlignVCenter
                        activeFocusOnTab: true
                        color: "black"
                        clip: true
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                        selectionColor: Luna.highlight
                        selectedTextColor: "white"
                        Accessible.name: "Find a setting"
                        onTextEdited: {
                            root.host.query = text.trim();
                            root.reveal();
                        }
                        onAccepted: root.choose()
                        Keys.onDownPressed: root.move(1)
                        Keys.onUpPressed: root.move(-1)
                        Keys.onEscapePressed: root.leavePane()

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !search.text && !search.activeFocus
                            text: "Find a setting"
                            color: "#757575"
                            font: search.font
                        }
                    }

                    Item {
                        width: 21
                        height: parent.height
                        anchors.right: parent.right

                        LunaIcon {
                            anchors.centerIn: parent
                            size: 15
                            visible: !search.text
                            name: "system-search"
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "×"
                            visible: !!search.text
                            color: Luna.ink
                            font.family: Luna.face
                            font.pixelSize: 17
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.clearSearch();
                                root.focusSearch();
                                root.reveal();
                            }
                        }
                    }
                }

                Text {
                    anchors.top: field.bottom
                    anchors.topMargin: 12
                    x: 8
                    width: parent.width - 16
                    visible: list.count === 0
                    text: "No settings found."
                    wrapMode: Text.WordWrap
                    color: Luna.ink
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }

                ListView {
                    id: list

                    anchors.fill: parent
                    anchors.margins: 5
                    anchors.topMargin: field.y + field.height + 6
                    clip: true
                    model: root.host.shown
                    activeFocusOnTab: true
                    keyNavigationEnabled: false
                    boundsBehavior: Flickable.StopAtBounds
                    highlightMoveDuration: 0
                    Keys.onDownPressed: root.move(1)
                    Keys.onUpPressed: root.move(-1)
                    Keys.onReturnPressed: root.choose()
                    Keys.onEnterPressed: root.choose()
                    Keys.onEscapePressed: root.leavePane()
                    Keys.onPressed: event => {
                        if (event.key === Qt.Key_Home || event.key === Qt.Key_End) {
                            root.move(event.key === Qt.Key_Home ? -list.count : list.count);
                            event.accepted = true;
                        }
                    }
                    onVisibleChanged: if (visible) Qt.callLater(root.reveal)
                    onHeightChanged: if (visible) Qt.callLater(root.reveal)

                    delegate: Rectangle {
                        id: row

                        required property var modelData
                        required property int index
                        readonly property bool selected: index === list.currentIndex
                        width: list.width - (list.contentHeight > list.height ? 8 : 0)
                        height: Math.max(24, Luna.text + 11)
                        color: selected ? Luna.highlight : rowHit.containsMouse ? "#eef4ff" : "transparent"
                        border.color: selected && list.activeFocus ? "#173c79" : "transparent"

                        LunaIcon {
                            x: 4
                            anchors.verticalCenter: parent.verticalCenter
                            size: 16
                            name: root.artwork(row.modelData.key)
                        }

                        Text {
                            x: 25
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - 3
                            text: row.modelData.name
                            textFormat: Text.PlainText
                            color: row.selected ? "white" : "#134aab"
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                            font.underline: rowHit.containsMouse
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: rowHit

                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selectPage(row.modelData.key)
                        }

                        Accessible.role: Accessible.ListItem
                        Accessible.name: modelData.name
                        Accessible.onPressAction: root.selectPage(modelData.key)
                    }
                }

                Rectangle {
                    visible: list.contentHeight > list.height
                    x: parent.width - 11
                    y: list.y
                    width: 7
                    height: list.height
                    radius: 2
                    color: "#f1f4fc"

                    Rectangle {
                        width: parent.width
                        height: Math.max(16, parent.height * list.visibleArea.heightRatio)
                        y: parent.height * list.visibleArea.yPosition
                        color: "#aac6f8"
                        border.color: "#7299d4"
                        radius: 2
                    }

                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -2
                        function scroll(y) {
                            const limit = Math.max(0, list.contentHeight - list.height);
                            list.contentY = Math.max(0, Math.min(limit, y / height * list.contentHeight - list.height / 2));
                        }
                        onPressed: mouse => scroll(mouse.y)
                        onPositionChanged: mouse => { if (pressed) scroll(mouse.y); }
                    }
                }
            }
        }
    }
}
