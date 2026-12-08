import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import Musica.Creator

// The theme's font (one installed on the computer, or a font file the theme
// brings) and its eight text sizes.
NumberPage {
    id: root
    sample: "font"
    property string problem: ""

    groups: [{ name: qsTr("sizes"), rows: [
        ["fontLogo", qsTr("MUSICA, in the title bar"), 8, 80, 1],
        ["fontHeading", qsTr("page titles"), 8, 120, 1],
        ["fontEmptyTitle", qsTr("“nothing here” titles"), 8, 100, 1],
        ["fontListTitle", qsTr("album titles in the list view"), 8, 80, 1],
        ["fontSection", qsTr("section headings"), 8, 80, 1],
        ["fontField", qsTr("fields, dropdowns, buttons"), 8, 40, 1],
        ["fontNowPlaying", qsTr("the song playing, in the player bar"), 8, 48, 1],
        ["fontBody", qsTr("most other text"), 8, 32, 1] ] }]

    Text {
        leftPadding: Theme.pageMargin
        topPadding: Theme.get("Creator.heading.top", 24)
        bottomPadding: Theme.get("Creator.heading.bottom", 8)
        text: qsTr("font")
        color: Theme.textPrimary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSection
    }

    Text { // the font itself, as a sample
        leftPadding: Theme.pageMargin
        width: parent.width
        elide: Text.ElideRight
        text: Document.fontFile !== "" ? qsTr("%1, from %2").arg(Document.values.fontFamily).arg(Document.fontFile)
                                       : Document.values.fontFamily
        color: Theme.textPrimary
        font.family: Document.values.fontFamily
        font.pixelSize: Theme.get("Creator.font.sample", 32)
    }

    Row {
        x: Theme.pageMargin
        topPadding: Theme.get("Creator.row.gap", 16)
        spacing: Theme.get("Creator.row.gap", 16)
        TextField { // narrows the installed fonts
            id: search
            width: Theme.get("Creator.font.search", 220)
            height: Theme.get("Field.height", 41)
            leftPadding: Theme.get("Creator.field.padding", 20)
            rightPadding: leftPadding
            placeholderText: qsTr("search fonts")
            placeholderTextColor: Theme.fieldPlaceholder
            color: Theme.fieldText
            selectionColor: Theme.accent
            selectedTextColor: Theme.textOnAccent
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontField
            background: Rectangle { radius: height / 2; color: Theme.field }
            onAccepted: installed.popup.open()
        }
        Dropdown { // a font installed on this computer
            id: installed
            width: Theme.get("Creator.font.dropdown", 300)
            readonly property var allFamilies: Qt.fontFamilies()
            readonly property var families: allFamilies.filter(
                f => f.toLowerCase().indexOf(search.text.trim().toLowerCase()) >= 0)
            model: families
            displayText: search.text.trim() === "" ? qsTr("an installed font (%1)").arg(allFamilies.length)
                         : families.length === 0 ? qsTr("no font matches")
                         : qsTr("%1 matching fonts").arg(families.length)
            enabled: families.length > 0
            onActivated: index => {
                root.problem = Document.setValue("fontFamily", families[index])
                Document.resetFontFile() // a chosen family wins over a file anyway
            }
        }
    }

    Row { // or a file of its own
        x: Theme.pageMargin
        topPadding: Theme.get("Creator.row.gap", 16)
        spacing: Theme.get("Creator.row.gap", 16)
        PillButton {
            text: qsTr("use a font file")
            onClicked: fontDialog.open()
        }
        PillButton {
            visible: Document.changedKeys.indexOf("fontFamily") >= 0 || Document.fontFile !== ""
            text: qsTr("back to the base theme's font")
            onClicked: { root.problem = ""; Document.reset("fontFamily"); Document.resetFontFile() }
        }
    }

    Text {
        leftPadding: Theme.pageMargin
        topPadding: Theme.get("Creator.font.noteTop", 8)
        width: parent.width - Theme.pageMargin
        wrapMode: Text.Wrap
        text: root.problem !== "" ? root.problem
              : qsTr("an installed font only shows on computers that have it; a font file goes with the theme (it becomes a folder theme)")
        color: root.problem !== "" ? Theme.errorText : Theme.textSecondary
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontBody
    }

    FileDialog {
        id: fontDialog
        title: qsTr("a font for the theme")
        nameFilters: [qsTr("fonts (*.ttf *.otf)")]
        onAccepted: {
            Document.reset("fontFamily") // the file's own family, then
            root.problem = Document.setFontFile(selectedFile)
        }
    }
}
