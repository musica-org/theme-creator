import QtQuick
import QtQuick.Controls.Basic
import Musica.Creator

// One colour of the theme: a swatch that opens the picker, its name and what
// it colours, its hex code, "reset" when the theme changes it, and a warning
// when it's hard to tell apart from a colour it's drawn on or under.
Item {
    id: row
    required property string key
    required property string description

    readonly property color value: Document.values[key]
    readonly property bool changed: Document.changedKeys.indexOf(key) >= 0
    readonly property var warnings: Document.contrast[key] || []
    property string problem: ""

    width: parent ? parent.width : 0
    height: Math.max(Theme.get("Creator.colour.height", 56), texts.height + Theme.get("Creator.colour.padding", 12))

    Checkerboard { // behind a see-through colour
        anchors.fill: swatch
        radius: swatch.radius
        visible: row.value.a < 1
    }

    Rectangle { // swatch
        id: swatch
        x: Theme.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.swatch.size", 40)
        height: width
        radius: Theme.checkboxRadius
        color: row.value
        border.width: Theme.get("Creator.swatch.border", 1)
        border.color: Theme.divider
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: { picker.colour = row.value; picker.open() }
        }
        ColourPicker {
            id: picker
            y: swatch.height + Theme.get("Creator.picker.gap", 8)
            onPicked: colour => { row.problem = Document.setValue(row.key, colour.toString()) }
        }
    }

    Column {
        id: texts
        x: swatch.x + swatch.width + Theme.get("Creator.row.gap", 16)
        anchors.verticalCenter: parent.verticalCenter
        width: field.x - x - Theme.get("Creator.row.gap", 16)
        Text {
            width: parent.width
            text: row.key
            elide: Text.ElideRight
            color: Theme.textPrimary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontField
        }
        Text {
            width: parent.width
            text: row.description
            wrapMode: Text.Wrap
            color: Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }
        Text { // hard to read: against which colours, and how bad
            width: parent.width
            visible: row.warnings.length > 0 || row.problem !== ""
            wrapMode: Text.Wrap
            text: row.problem !== "" ? row.problem
                  : qsTr("hard to see on or under %1").arg(row.warnings.map(w => qsTr("%1 (%2:1, needs %3:1)")
                                                                    .arg(w.against).arg(w.ratio).arg(w.needed)).join(", "))
            color: Theme.errorText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }
    }

    TextField {
        id: field
        x: parent.width - width - Theme.get("Creator.colour.resetSpace", 64)
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.colour.fieldWidth", 150)
        height: Theme.get("Field.height", 41)
        leftPadding: Theme.get("Creator.field.padding", 20)
        rightPadding: leftPadding
        text: row.value.toString()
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
                text = Qt.binding(() => row.value.toString())
        }
    }

    IconButton {
        x: field.x + field.width + Theme.get("Creator.row.gap", 16)
        anchors.verticalCenter: parent.verticalCenter
        visible: row.changed
        source: Theme.iconSource("close")
        toolTip: qsTr("back to the base theme's colour")
        onClicked: { row.problem = ""; Document.reset(row.key) }
    }
}
