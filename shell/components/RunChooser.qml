import QtQuick
import QtQuick.Dialogs
import qs.services

FileDialog {
    id: chooser

    required property TextInput field

    title: "Browse"
    currentFolder: "file://" + Places.home
    onAccepted: {
        field.text = decodeURIComponent(selectedFile.toString().replace(/^file:\/\//, ""));
        field.forceActiveFocus();
        field.selectAll();
    }
    onRejected: field.forceActiveFocus()

    Binding {
        target: Panels
        property: "browsing"
        when: chooser.visible
        value: true
    }
}
