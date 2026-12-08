import QtQuick
import Musica.Creator

// The layout's main sizes; then the single numbers ("details") the theme
// sets, until the advanced page (step 4) lists all of them.
NumberPage {
    id: root
    groups: [{ name: qsTr("layout"), rows: [
        ["titleBarHeight", qsTr("the title bar's height"), 40, 160, 1],
        ["playerBarHeight", qsTr("the player bar's height"), 60, 200, 1],
        ["coverSize", qsTr("covers in the grid"), 80, 320, 1],
        ["coverGapX", qsTr("space between covers, across"), 0, 120, 1],
        ["coverGapY", qsTr("space between covers, down"), 0, 120, 1],
        ["captionHeight", qsTr("room for the title and artist under a cover"), 30, 120, 1],
        ["listCoverSize", qsTr("covers in the list view"), 40, 240, 1],
        ["listRowPitch", qsTr("from one row of the list view to the next"), 60, 300, 1],
        ["pageMargin", qsTr("the left edge of pages and options"), 0, 120, 1],
        ["buttonHeight", qsTr("dialog buttons"), 20, 64, 1] ] }]

    below: Column {
        width: root.width
        readonly property var details: Document.changedKeys.filter(k => k.indexOf(".") >= 0)
        visible: details.length > 0
        Text {
            leftPadding: Theme.pageMargin
            topPadding: Theme.get("Creator.heading.top", 24)
            bottomPadding: Theme.get("Creator.heading.bottom", 8)
            text: qsTr("details")
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSection
        }
        Repeater {
            model: parent.details
            delegate: ValueRow {
                required property string modelData
                key: modelData
            }
        }
    }
}
