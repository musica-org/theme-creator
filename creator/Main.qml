import QtQuick
import QtQuick.Controls.Basic
import Musica.Core
import Musica.Creator

// Musica Theme Creator. Step 1 (PLAN.md): pick a theme to start from or to
// edit, change values as text, save. The creator is drawn in Musica's own
// theme; the theme being edited is Document's.
ApplicationWindow {
    id: app
    width: Theme.get("Creator.window.width", 1500)
    height: Theme.get("Creator.window.height", 860)
    visible: true
    title: (Document.modified ? "• " : "") + Document.name + " — " + qsTr("Musica Theme Creator")
    color: Theme.background
    font.family: Theme.fontFamily

    required property var previewWindow // Preview.qml, in the preview's own QML engine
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
                width: Theme.get("Creator.open.width", 420)
                model: app.themeNames
                displayText: qsTr("start a theme, or open one")
                onActivated: index => {
                    const error = Document.open(Themes.themes[index].id)
                    app.say(error ? error : "", error !== "")
                }
            }
            PillButton {
                text: qsTr("save")
                accent: true
                enabled: Document.modified || Document.file === ""
                onClicked: {
                    const error = Document.save()
                    app.say(error ? error : qsTr("saved in %1").arg(Document.file), error !== "")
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

            Dropdown { // the theme this one builds on
                width: Theme.get("Creator.metaField.width", 230)
                // Every theme but this one, by the name "extends" uses.
                readonly property var bases: Themes.themes.map(t => t.id.replace(/^user\//, ""))
                                                          .filter(id => id !== Document.name || Document.file === "")
                model: bases.map(id => Themes.themes.find(t => t.id.replace(/^user\//, "") === id).name)
                displayText: qsTr("based on %1").arg(Document.base)
                onActivated: index => Document.base = bases[index]
            }
        }

        Text {
            x: Theme.pageMargin
            width: parent.width - 2 * Theme.pageMargin
            text: app.message !== "" ? app.message
                  : Document.file !== "" ? qsTr("editing %1").arg(Document.file)
                  : qsTr("not saved yet: it goes in Musica's themes folder as “%1.json”").arg(Document.name)
            color: app.messageIsError ? Theme.errorText : Theme.textSecondary
            elide: Text.ElideMiddle
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }

        Rectangle { width: parent.width; height: Theme.get("Creator.divider.height", 1); color: Theme.divider }
    }

    TabSwitch {
        id: pages
        anchors.top: topArea.bottom
        anchors.topMargin: Theme.get("Creator.pages.top", 16)
        x: Theme.pageMargin
        labels: [qsTr("colours"), qsTr("everything else")]
    }

    Item {
        id: editor
        anchors.top: pages.bottom
        anchors.topMargin: Theme.get("Creator.pages.gap", 8)
        anchors.bottom: parent.bottom
        width: parent.width * Theme.get("Creator.editor.share", 0.5)

        ColoursPage {
            anchors.fill: parent
            visible: pages.currentIndex === 0
        }

        ListView {
            anchors.fill: parent
            visible: pages.currentIndex === 1
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ScrollBar.vertical: ScrollBar {}
            // Every key, under its section's name; then the details this theme sets.
            model: {
                const rows = []
                for (const s of Document.sections) {
                    if (s.keys.length === 0 || s.name === "colors") // colours have their own page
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

    WindowContainer { // the preview: the theme being edited
        anchors.top: topArea.bottom
        anchors.bottom: parent.bottom
        anchors.left: editor.right
        anchors.right: parent.right
        anchors.margins: Theme.get("Creator.preview.margin", 24)
        window: app.previewWindow
    }
}
