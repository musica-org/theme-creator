import QtQuick
import QtQuick.Controls.Basic

// The theme's 37 colours, in groups, each with what it colours in Musica
// (as in Musica's docs/themes.md).
Flickable {
    id: root
    contentHeight: column.height + Theme.get("Creator.page.bottom", 24)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {}

    readonly property var groups: [
        { name: qsTr("background and surfaces"), colours: [
            ["background", qsTr("the window, popups")],
            ["surface", qsTr("the title bar, the player bar, the queue panel")],
            ["surfaceHigh", qsTr("the tab switch, menus, empty covers")],
            ["divider", qsTr("the line under the title bar")],
            ["scrim", qsTr("the dimming behind popups")],
            ["popupBorder", qsTr("popups' border")] ] },
        { name: qsTr("text"), colours: [
            ["textPrimary", qsTr("most text")],
            ["textSecondary", qsTr("artists, times, hints")],
            ["textDisabled", qsTr("text that can't be used right now")] ] },
        { name: qsTr("accent"), colours: [
            ["accent", qsTr("the selected tab, what's playing, progress, main buttons, popup title bars")],
            ["accentHover", qsTr("main buttons under the mouse")],
            ["accentDisabled", qsTr("main buttons that can't be used right now")],
            ["textOnAccent", qsTr("text and icons on the accent colour")] ] },
        { name: qsTr("icons"), colours: [
            ["icon", qsTr("most icons")],
            ["iconWindow", qsTr("minimize, maximize and close")],
            ["iconActive", qsTr("shuffle and repeat when they're on")] ] },
        { name: qsTr("fields and buttons"), colours: [
            ["field", qsTr("dropdowns, text fields, hotkey pills")],
            ["fieldText", qsTr("text in fields")],
            ["fieldPlaceholder", qsTr("a field's hint before anything is typed")],
            ["fieldHighlight", qsTr("the chosen line in a dropdown")],
            ["fieldIcon", qsTr("icons in fields")],
            ["button", qsTr("other buttons")],
            ["buttonHover", qsTr("other buttons under the mouse")],
            ["checkbox", qsTr("a ticked checkbox")],
            ["checkmark", qsTr("the tick in it")],
            ["sliderActive", qsTr("the filled part of the equalizer and crossfade sliders")],
            ["sliderInactive", qsTr("their empty part")],
            ["track", qsTr("the empty part of the progress and volume bars")] ] },
        { name: qsTr("menus"), colours: [
            ["menuBorder", qsTr("right-click menus' border")],
            ["menuDivider", qsTr("the lines between their sections")] ] },
        { name: qsTr("states"), colours: [
            ["hover", qsTr("hover and selection highlights (drawn faintly)")],
            ["coverDim", qsTr("darkens a playlist picture under the mouse")] ] },
        { name: qsTr("errors"), colours: [
            ["error", qsTr("a field's border when what's typed is wrong")],
            ["errorText", qsTr("the message saying why")] ] },
        { name: qsTr("folders"), colours: [
            ["folder", qsTr("folder icons in options › files")],
            ["folderAdd", qsTr("the \"add folder\" icon")],
            ["folderMark", qsTr("the mark on a folder icon")] ] },
    ]

    Column {
        id: column
        width: root.width
        Repeater {
            model: root.groups
            delegate: Column {
                required property var modelData
                width: column.width
                Text {
                    leftPadding: Theme.pageMargin
                    topPadding: Theme.get("Creator.heading.top", 24)
                    bottomPadding: Theme.get("Creator.heading.bottom", 8)
                    text: modelData.name
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSection
                }
                Repeater {
                    model: modelData.colours
                    delegate: ColourRow {
                        required property var modelData
                        key: modelData[0]
                        description: modelData[1]
                    }
                }
            }
        }
    }
}
