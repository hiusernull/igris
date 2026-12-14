import QtQuick
import Qt.labs.folderlistmodel

FolderListModel {
    id: root

    required property string path
    readonly property string directory: path.replace(/\/+$/, "") || "/"
    readonly property string parentPath: directory.slice(0, directory.lastIndexOf("/")) || "/"
    readonly property bool present: directory === "/" || probe.found
    readonly property int available: present && status === FolderListModel.Ready ? count : 0

    readonly property FolderListModel probe: FolderListModel {
        property bool found: false

        folder: "file://" + root.parentPath
        showFiles: false
        showHidden: true
        function refresh() {
            const index = indexOf("file://" + root.directory);
            found = status === FolderListModel.Ready && index >= 0 && get(index, "filePath") === root.directory;
        }
        onStatusChanged: refresh()
        onCountChanged: refresh()
    }

    onDirectoryChanged: probe.refresh()
    folder: present ? "file://" + directory : ""
}
