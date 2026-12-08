import QtQuick

// How round things are, and the layout's main sizes.
NumberPage {
    sample: "radius"
    groups: [{ name: qsTr("corners"), rows: [
        ["windowRadius", qsTr("the window"), 0, 80, 0.5],
        ["barRadius", qsTr("title and player bars, the album and playlist track panels"), 0, 80, 0.5],
        ["tabRadius", qsTr("tab switches, play buttons, track rows, menus, “new playlist” tiles"), 0, 60, 0.5],
        ["popupRadius", qsTr("popups and their title bars"), 0, 60, 0.5],
        ["buttonRadius", qsTr("dialog buttons, hotkey pills"), 0, 40, 0.5],
        ["highlightRadius", qsTr("hover highlights in lists, menus, dropdowns"), 0, 40, 0.5],
        ["trackRadius", qsTr("progress and volume bars"), 0, 20, 0.5],
        ["checkboxRadius", qsTr("checkboxes"), 0, 20, 0.5],
        ["queueRadius", qsTr("the queue panel's top corners"), 0, 80, 0.5],
        ["coverRadius", qsTr("covers, at grid size (smaller ones in proportion)"), 0, 90, 0.5] ] }]
}
