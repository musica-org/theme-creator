import QtQuick
import QtQuick.Controls.Basic
import Musica.Creator

// One number of the theme: its name and what it does, a slider, the number,
// and "reset" when the theme changes it. `sample` shows it at work: "radius"
// (a rounded square), "font" (text at that size) or nothing.
Item {
    id: row
    required property string key
    required property string description
    property real from: 0
    property real to: 100
    property real step: 1
    property string sample: ""

    readonly property real value: Number(Document.values[key])
    readonly property bool changed: Document.changedKeys.indexOf(key) >= 0
    property string problem: ""

    width: parent ? parent.width : 0
    height: Math.max(Theme.get("Creator.number.height", 64), texts.height + Theme.get("Creator.colour.padding", 12))

    Column {
        id: texts
        x: Theme.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.number.textWidth", 250)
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
        Text {
            width: parent.width
            visible: row.problem !== ""
            text: row.problem
            wrapMode: Text.Wrap
            color: Theme.errorText
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }
    }

    OptionSlider {
        id: slider
        x: texts.x + texts.width + Theme.get("Creator.row.gap", 16)
        anchors.verticalCenter: parent.verticalCenter
        width: field.x - x - Theme.get("Creator.row.gap", 16)
        from: row.from
        to: Math.max(row.to, row.value)
        stepSize: row.step
        value: row.value
        onMoved: row.problem = Document.setValue(row.key, String(Math.round(value / row.step) * row.step))
    }

    TextField {
        id: field
        x: parent.width - width - Theme.get("Creator.number.right", 64) - sampleArea.width
        anchors.verticalCenter: parent.verticalCenter
        width: Theme.get("Creator.number.fieldWidth", 100)
        height: Theme.get("Field.height", 41)
        leftPadding: Theme.get("Creator.field.padding", 20)
        rightPadding: leftPadding
        text: String(row.value)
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
                text = Qt.binding(() => String(row.value))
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

    Item { // the sample, at the right
        id: sampleArea
        anchors.right: parent.right
        anchors.rightMargin: Theme.pageMargin
        anchors.verticalCenter: parent.verticalCenter
        width: row.sample !== "" ? Theme.get("Creator.number.sampleWidth", 90) : 0
        height: Theme.get("Creator.number.sampleHeight", 56)
        Rectangle {
            visible: row.sample === "radius"
            anchors.centerIn: parent
            width: parent.height
            height: width
            // Half the radius, at most half the square: rounder means rounder, 0 to ~60.
            radius: Math.min(width / 2, row.value / 2)
            color: Theme.textSecondary
        }
        Text {
            visible: row.sample === "font"
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            text: qsTr("Aa")
            color: Theme.textPrimary
            font.family: Document.values.fontFamily
            font.pixelSize: Math.min(row.value, parent.height)
        }
    }
}
