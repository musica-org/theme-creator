import QtQuick

// How strongly states show, and how fast things move.
NumberPage {
    groups: [
        { name: qsTr("states"), rows: [
            ["hoverOpacity", qsTr("rows under the mouse"), 0, 1, 0.01],
            ["listHoverOpacity", qsTr("list view rows under the mouse"), 0, 1, 0.01],
            ["iconHoverOpacity", qsTr("icon buttons and checkboxes under the mouse"), 0, 1, 0.01],
            ["selectedOpacity", qsTr("what's selected"), 0, 1, 0.01],
            ["pressedOpacity", qsTr("a button being pressed"), 0, 1, 0.01],
            ["disabledOpacity", qsTr("what can't be used right now"), 0, 1, 0.01],
            ["dimOpacity", qsTr("row buttons until hovered, played songs in the queue"), 0, 1, 0.01] ] },
        { name: qsTr("motion"), rows: [
            ["animationSpeed", qsTr("2 is twice as fast, 0.5 half as fast, 0 turns animations off"), 0, 3, 0.05] ] },
    ]
}
