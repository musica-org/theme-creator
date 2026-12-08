import QtQuick
import QtQuick.Controls.Basic
import Musica.Creator

// One value of the theme: its key, a swatch for colours, a field to change it,
// and "reset" when the theme changes it. Step 1's plain editor: the sections
// get their own controls (colour picker, sliders, …) in the next steps.
Item {
    id: row
    required property string key

    readonly property var value: Document.values[key]
    readonly property bool isColor: typeof value === "object" && value !== null && value.r !== undefined
    readonly property bool changed: Document.changedKeys.indexOf(key) >= 0
    // As written in the file: "#ff8800" (QML writes colours as #rrggbb, or
    // #aarrggbb when see-through, like Musica's themes), "20".
    readonly property string valueText: value === undefined ? "" : String(value)
    property string problem: ""

    width: parent ? parent.width : 0
    height: Theme.get("Creator.row.height", 48)

    Text {
        x: Theme.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.row.keyWidth", 260)
        elide: Text.ElideRight
        text: row.key
        color: row.changed ? Theme.textPrimary : Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontField
    }

    Rectangle { // swatch
        id: swatch
        x: Theme.pageMargin + Theme.get("Creator.row.keyWidth", 260)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.swatch.size", 32)
        height: width
        radius: Theme.checkboxRadius
        visible: row.isColor
        color: row.isColor ? row.value : "transparent"
        border.width: Theme.get("Creator.swatch.border", 1)
        border.color: Theme.divider
    }

    TextField {
        id: field
        x: swatch.x + swatch.width + Theme.get("Creator.row.gap", 16)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.field.width", 260)
        height: Theme.get("Field.height", 41)
        leftPadding: Theme.get("Creator.field.padding", 20)
        rightPadding: leftPadding
        text: row.valueText
        color: Theme.fieldText
        selectionColor: Theme.accent
        selectedTextColor: Theme.textOnAccent
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontField
        background: Rectangle {
            radius: height / 2
            color: Theme.field
            border.width: row.problem ? Theme.get("Creator.field.borderWidth", 2) : 0
            border.color: Theme.error
        }
        onEditingFinished: {
            row.problem = Document.setValue(row.key, text)
            if (!row.problem)
                text = Qt.binding(() => row.valueText)
        }
    }

    IconButton {
        x: field.x + field.width + Theme.get("Creator.row.gap", 16)
        anchors.verticalCenter: parent.verticalCenter
        visible: row.changed
        source: Theme.iconSource("close")
        toolTip: qsTr("back to the base theme's value")
        onClicked: { row.problem = ""; Document.reset(row.key) }
    }

    Text { // why the value wasn't taken
        x: field.x + field.width + Theme.get("Creator.row.problemX", 64)
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - x - Theme.pageMargin
        visible: row.problem !== ""
        text: row.problem
        elide: Text.ElideRight
        color: Theme.errorText
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
    }
}
