import QtQuick
import QtQuick.Controls.Basic
import Musica.Core
import Musica.Creator

// Musica Theme Creator. Step 1 (PLAN.md): pick a theme to start from or to
// edit, change values as text, save. The creator is drawn in Musica's own
// theme; the theme being edited is Document's.
ApplicationWindow {
    id: window
    width: Theme.get("Creator.window.width", 1100)
    height: Theme.get("Creator.window.height", 760)
    visible: true
    title: (Document.modified ? "• " : "") + Document.name + " — " + qsTr("Musica Theme Creator")
    color: Theme.background
    font.family: Theme.fontFamily

    property string message: ""
    property bool messageIsError: false
    function say(text, isError) { message = text; messageIsError = isError }

    // Themes to start from or to open: built-ins start a copy, the user's
    // own are edited in place.
    readonly property var themeNames: Themes.themes.map(t => t.builtIn ? qsTr("new, from %1").arg(t.name)
                                                                         : qsTr("edit %1").arg(t.name))

    Column {
        id: topArea
        width: parent.width
        topPadding: Theme.get("Creator.header.top", 24)
        spacing: Theme.get("Creator.header.spacing", 16)

        Row {
            x: Theme.pageMargin
            spacing: Theme.get("Creator.header.gap", 16)

            Dropdown {
                id: picker
                model: window.themeNames
                displayText: qsTr("start or open…")
                onActivated: index => {
                    const error = Document.open(Themes.themes[index].id)
                    window.say(error ? error : "", error !== "")
                }
            }
            PillButton {
                text: qsTr("save")
                accent: true
                enabled: Document.modified || Document.file === ""
                onClicked: {
                    const error = Document.save()
                    window.say(error ? error : qsTr("saved in %1").arg(Document.file), error !== "")
                }
            }
        }

        Row {
            x: Theme.pageMargin
            spacing: Theme.get("Creator.header.gap", 16)
            Repeater {
                model: [
                    { label: qsTr("name"), prop: "name" },
                    { label: qsTr("author"), prop: "author" },
                    { label: qsTr("description"), prop: "description" },
                    { label: qsTr("based on"), prop: "base" },
                ]
                delegate: TextField {
                    required property var modelData
                    width: Theme.get("Creator.metaField.width", 230)
                    height: Theme.get("Field.height", 41)
                    leftPadding: Theme.get("Creator.field.padding", 20)
                    rightPadding: leftPadding
                    placeholderText: modelData.label
                    placeholderTextColor: Theme.fieldPlaceholder
                    text: Document[modelData.prop]
                    color: Theme.fieldText
                    selectionColor: Theme.accent
                    selectedTextColor: Theme.textOnAccent
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontField
                    readOnly: modelData.prop === "name" && Document.file !== "" // the file is named after it
                    background: Rectangle { radius: height / 2; color: Theme.field }
                    onEditingFinished: Document[modelData.prop] = text
                }
            }
        }

        Text {
            x: Theme.pageMargin
            width: parent.width - 2 * Theme.pageMargin
            text: window.message !== "" ? window.message
                  : Document.file !== "" ? qsTr("editing %1").arg(Document.file)
                  : qsTr("not saved yet: it goes in Musica's themes folder as “%1.json”").arg(Document.name)
            color: window.messageIsError ? Theme.errorText : Theme.textSecondary
            elide: Text.ElideMiddle
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }

        Rectangle { width: parent.width; height: Theme.get("Creator.divider.height", 1); color: Theme.divider }
    }

    ListView {
        anchors.top: topArea.bottom
        anchors.bottom: parent.bottom
        width: parent.width
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        ScrollBar.vertical: ScrollBar {}
        // Every key, under its section's name; then the details this theme sets.
        model: {
            const rows = []
            for (const s of Document.sections) {
                if (s.keys.length === 0)
                    continue
                rows.push({ heading: s.name })
                for (const k of s.keys)
                    rows.push({ key: k })
            }
            const details = Document.changedKeys.filter(k => k.indexOf(".") >= 0)
            if (details.length > 0) {
                rows.push({ heading: "details" })
                for (const k of details)
                    rows.push({ key: k })
            }
            return rows
        }
        delegate: Loader {
            required property var modelData
            width: ListView.view.width
            sourceComponent: modelData.heading !== undefined ? heading : value
            Component {
                id: heading
                Text {
                    leftPadding: Theme.pageMargin
                    topPadding: Theme.get("Creator.heading.top", 24)
                    bottomPadding: Theme.get("Creator.heading.bottom", 8)
                    text: modelData.heading
                    color: Theme.textPrimary
                    font.family: Theme.fontFamily
                    font.pixelSize: Theme.fontSection
                }
            }
            Component {
                id: value
                ValueRow { key: modelData.key }
            }
        }
    }
}
