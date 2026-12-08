import QtQuick
import QtQuick.Controls.Basic

// A small Musica drawn in the theme being edited (this QML engine's Theme is
// the document's): title bar, albums, the player bar, a popup and some
// controls. Musica's own parts where they work on their own (TabSwitch,
// CoverArt, IconButton, Dropdown, checkbox, slider); the rest is drawn with
// the same theme keys Musica uses for it.
Rectangle {
    id: root
    color: Theme.background
    radius: Theme.windowRadius * zoom
    clip: true

    // Musica's layout is for a ~1300 px window: draw it at that size, scaled.
    readonly property real designWidth: Theme.get("Creator.preview.designWidth", 1300)
    readonly property real zoom: width / designWidth

    Item {
        width: root.designWidth
        height: root.height / root.zoom
        transformOrigin: Item.TopLeft
        scale: root.zoom

        Rectangle { // title bar
            id: titleBar
            width: parent.width
            height: Theme.titleBarHeight
            color: Theme.surface
            radius: Theme.barRadius
            Text {
                x: Theme.pageMargin
                anchors.verticalCenter: parent.verticalCenter
                text: "MUSICA"
                color: Theme.textPrimary
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontLogo
            }
            TabSwitch { anchors.centerIn: parent }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: Theme.get("TitleBar.Row.rightMargin", 30)
                anchors.verticalCenter: parent.verticalCenter
                spacing: Theme.get("Creator.preview.gap", 16)
                IconButton { source: Theme.iconSource("settings") }
                IconButton { source: Theme.iconSource("close", "iconWindow") }
            }
        }
        Rectangle {
            y: titleBar.height
            width: parent.width
            height: Theme.get("Creator.divider.height", 1)
            color: Theme.divider
        }

        Grid { // albums
            id: grid
            x: Theme.pageMargin
            y: titleBar.height + Theme.get("Creator.preview.gridTop", 40)
            columns: 4
            columnSpacing: Theme.coverGapX
            rowSpacing: Theme.coverGapY
            Repeater {
                model: [[qsTr("an album"), qsTr("an artist")], [qsTr("now playing"), qsTr("another artist")],
                        [qsTr("a third album"), qsTr("a band")], [qsTr("singles"), qsTr("various artists")],
                        [qsTr("live"), qsTr("a band")], [qsTr("demos"), qsTr("an artist")],
                        [qsTr("b-sides"), qsTr("a band")], [qsTr("remixes"), qsTr("various artists")]]
                delegate: Column {
                    required property var modelData
                    required property int index
                    CoverArt {
                        width: Theme.coverSize
                        height: Theme.coverSize
                        Rectangle { // the hover highlight, shown on the second
                            anchors.fill: parent
                            radius: parent.radius
                            color: Theme.hover
                            opacity: index === 1 ? Theme.selectedOpacity : 0
                        }
                    }
                    Item { width: 1; height: Theme.get("Creator.preview.captionGap", 8) }
                    Text {
                        width: Theme.coverSize
                        elide: Text.ElideRight
                        text: modelData[0]
                        color: index === 1 ? Theme.accent : Theme.textPrimary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontBody
                    }
                    Text {
                        width: Theme.coverSize
                        elide: Text.ElideRight
                        text: modelData[1]
                        color: Theme.textSecondary
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.get("AlbumGrid.cell.Text.fontSize", 14)
                    }
                }
            }
        }

        Rectangle { // a popup over a scrim, on the right
            id: popup
            anchors.right: parent.right
            anchors.rightMargin: Theme.pageMargin
            y: grid.y
            width: Theme.get("Creator.preview.popupWidth", 330)
            height: popupColumn.height + Theme.get("Creator.preview.popupPadding", 20)
            color: Theme.background
            radius: Theme.popupRadius
            border.width: Theme.get("Creator.preview.popupBorder", 1)
            border.color: Theme.popupBorder
            clip: true
            Column {
                id: popupColumn
                width: parent.width
                spacing: Theme.get("Creator.preview.popupSpacing", 14)
                Rectangle {
                    width: parent.width
                    height: Theme.get("Creator.preview.popupTitle", 44)
                    color: Theme.accent
                    radius: Theme.popupRadius
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("new playlist")
                        color: Theme.textOnAccent
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontField
                    }
                }
                Rectangle { // a field with an error
                    x: Theme.get("Creator.preview.popupInset", 20)
                    width: parent.width - 2 * x
                    height: Theme.get("Field.height", 41)
                    radius: height / 2
                    color: Theme.field
                    border.width: Theme.get("Creator.field.borderWidth", 2)
                    border.color: Theme.error
                    Text {
                        x: Theme.get("Creator.field.padding", 20)
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("road trip")
                        color: Theme.fieldText
                        font.family: Theme.fontFamily
                        font.pixelSize: Theme.fontField
                    }
                }
                Text {
                    x: Theme.get("Creator.preview.popupInset", 20)
                    text: qsTr("there's already a playlist called that")
                    color: Theme.errorText
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontBody
                }
                Dropdown {
                    x: Theme.get("Creator.preview.popupInset", 20)
                    width: parent.width - 2 * x
                    model: [qsTr("albums"), qsTr("playlists")]
                }
                OptionCheckBox { x: Theme.get("Creator.preview.popupInset", 20); checked: true }
                OptionSlider {
                    x: Theme.get("Creator.preview.popupInset", 20)
                    width: parent.width - 2 * x
                    value: 0.6
                }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: Theme.get("Creator.preview.popupInset", 20)
                    spacing: Theme.get("Creator.preview.gap", 16)
                    Repeater {
                        model: [false, true]
                        delegate: Rectangle {
                            required property bool modelData
                            width: Theme.get("Creator.preview.buttonWidth", 110)
                            height: Theme.buttonHeight
                            radius: Theme.buttonRadius
                            color: modelData ? Theme.accent : Theme.button
                            Text {
                                anchors.centerIn: parent
                                text: parent.modelData ? qsTr("create") : qsTr("cancel")
                                color: parent.modelData ? Theme.textOnAccent : Theme.textPrimary
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontBody
                            }
                        }
                    }
                }
            }
        }

        Rectangle { // player bar
            anchors.bottom: parent.bottom
            width: parent.width
            height: Theme.playerBarHeight
            color: Theme.surface
            radius: Theme.barRadius
            CoverArt {
                x: Theme.get("Creator.preview.playerInset", 24)
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.get("Creator.preview.playerCover", 72)
                height: width
            }
            Column {
                x: Theme.get("Creator.preview.playerText", 116)
                anchors.verticalCenter: parent.verticalCenter
                Text { text: qsTr("a song"); color: Theme.textPrimary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontNowPlaying }
                Text { text: qsTr("another artist"); color: Theme.textSecondary; font.family: Theme.fontFamily; font.pixelSize: Theme.fontBody }
            }
            Column {
                anchors.centerIn: parent
                spacing: Theme.get("Creator.preview.gap", 16)
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Theme.get("Creator.preview.gap", 16)
                    IconButton { source: Theme.iconSource("shuffle_on", "iconActive") }
                    IconButton { source: Theme.iconSource("skip_previous_filled") }
                    IconButton { source: Theme.iconSource("pause") }
                    IconButton { source: Theme.iconSource("skip_next_filled") }
                    IconButton { source: Theme.iconSource("repeat") }
                }
                Rectangle { // progress
                    width: Theme.get("Creator.preview.progress", 420)
                    height: Theme.get("Creator.preview.progressHeight", 6)
                    radius: Theme.trackRadius
                    color: Theme.track
                    Rectangle { width: parent.width * 0.4; height: parent.height; radius: parent.radius; color: Theme.accent }
                }
            }
            IconButton {
                anchors.right: parent.right
                anchors.rightMargin: Theme.get("Creator.preview.playerInset", 24)
                anchors.verticalCenter: parent.verticalCenter
                source: Theme.iconSource("volume_up")
            }
        }
    }
}
