import QtQuick
import QtQuick.Controls.Basic

// A page of numbers in groups: [{ name, rows: [[key, what it does, from, to,
// step]] }]; `sample` as in NumberRow. Anything put inside goes on top;
// `below` goes under the groups.
Flickable {
    id: root
    property var groups: []
    property string sample: ""
    default property alias above: topSlot.data
    property alias below: bottomSlot.data

    contentHeight: column.height + Theme.get("Creator.page.bottom", 24)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {}

    Column {
        id: column
        width: root.width
        Column { id: topSlot; width: parent.width }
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
                    model: modelData.rows
                    delegate: NumberRow {
                        required property var modelData
                        key: modelData[0]
                        description: modelData[1]
                        from: modelData[2]
                        to: modelData[3]
                        step: modelData[4]
                        sample: root.sample
                    }
                }
            }
        }
        Column { id: bottomSlot; width: parent.width }
    }
}
