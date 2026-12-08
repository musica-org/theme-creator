import QtQuick
import QtQuick.Controls.Basic
import QtQuick.Dialogs
import Musica.Creator

// Musica's icons as the theme draws them. Each can be replaced by an SVG of
// the theme's own, drawn as it is (not recoloured); that makes the theme a
// folder theme.
Flickable {
    id: root
    contentHeight: column.height + Theme.get("Creator.page.bottom", 24)
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: ScrollBar {}

    property string replacing: "" // the icon the file dialog is for
    property string problem: ""

    Column {
        id: column
        width: root.width
        spacing: Theme.get("Creator.heading.bottom", 8)

        Text {
            x: Theme.pageMargin
            topPadding: Theme.get("Creator.heading.top", 24)
            width: parent.width - 2 * Theme.pageMargin
            wrapMode: Text.Wrap
            text: root.problem !== "" ? root.problem
                  : qsTr("Musica's icons take the theme's icon colours (colours › icons). Click one to replace it with an SVG of your own, drawn just as you made it.")
            color: root.problem !== "" ? Theme.errorText : Theme.textSecondary
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontBody
        }

        Grid {
            id: grid
            x: Theme.pageMargin
            readonly property real cell: Theme.get("Creator.icons.cell", 120)
            columns: Math.max(1, Math.floor((root.width - 2 * Theme.pageMargin) / cell))
            Repeater {
                model: Document.iconNames
                delegate: Item {
                    id: tile
                    required property string modelData
                    readonly property bool own: Document.ownIcons.indexOf(modelData) >= 0
                    width: grid.cell
                    height: Theme.get("Creator.icons.height", 120)

                    Rectangle { // the tile: the theme's surface, as most icons sit on it
                        anchors.fill: parent
                        anchors.margins: Theme.get("Creator.icons.gap", 4)
                        radius: Theme.highlightRadius
                        color: Document.values.surface
                        border.width: tile.own ? Theme.get("Creator.field.borderWidth", 2) : 0
                        border.color: Theme.accent
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: Theme.get("Creator.icons.top", 16)
                            width: Theme.get("Creator.icons.size", 40)
                            height: width
                            sourceSize: Qt.size(width, height)
                            source: "image://themeicon/" + tile.modelData + "?" + Document.revision
                        }
                        Text {
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: Theme.get("Creator.icons.labelBottom", 8)
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WrapAnywhere // names like add_photo_alternate
                            maximumLineCount: 2
                            leftPadding: Theme.get("Creator.icons.gap", 4)
                            rightPadding: leftPadding
                            text: tile.modelData
                            color: Document.values.textSecondary
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.get("Creator.icons.label", 12)
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.replacing = tile.modelData; iconDialog.open() }
                        }
                        IconButton {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            size: Theme.get("Creator.icons.reset", 20)
                            visible: tile.own
                            source: Theme.iconSource("close")
                            toolTip: qsTr("back to Musica's icon")
                            onClicked: Document.resetIcon(tile.modelData)
                        }
                    }
                }
            }
        }
    }

    FileDialog {
        id: iconDialog
        title: qsTr("an icon for “%1”").arg(root.replacing)
        nameFilters: [qsTr("SVG pictures (*.svg)")]
        onAccepted: root.problem = Document.setIcon(root.replacing, selectedFile)
    }
}
