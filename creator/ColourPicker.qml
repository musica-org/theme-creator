import QtQuick
import QtQuick.Controls.Basic

// A colour picker in Musica's popup style: a saturation/brightness square, a
// hue bar, a see-through bar and the hex code. `picked` is sent as it's
// dragged, so the preview follows; `colour` is where it starts.
Popup {
    id: root

    property color colour: "black"
    signal picked(color colour)

    // HSV and alpha being edited; set from `colour` when opened.
    property real hue: 0
    property real saturation: 0
    property real brightness: 0
    property real alpha: 1
    readonly property color current: Qt.hsva(hue, saturation, brightness, alpha)

    function pick() { root.picked(root.current) }

    onAboutToShow: {
        // A grey has no hue of its own: keep the last one so the bar doesn't jump.
        if (colour.hsvHue >= 0)
            hue = colour.hsvHue
        saturation = colour.hsvSaturation
        brightness = colour.hsvValue
        alpha = colour.a
        hex.text = colour.toString()
    }

    readonly property real pad: Theme.get("Creator.picker.padding", 16)
    readonly property real squareSize: Theme.get("Creator.picker.size", 220)
    readonly property real barHeight: Theme.get("Creator.picker.barHeight", 18)

    width: squareSize + 2 * pad
    padding: pad
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: Rectangle {
        color: Theme.background
        radius: Theme.popupRadius
        border.width: Theme.get("Creator.picker.border", 1)
        border.color: Theme.popupBorder
    }

    contentItem: Column {
        id: contents
        spacing: Theme.get("Creator.picker.spacing", 12)

        Rectangle { // saturation left to right, brightness bottom to top
            id: square
            width: root.squareSize
            height: root.squareSize
            radius: Theme.highlightRadius
            color: Qt.hsva(root.hue, 1, 1, 1)
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "white" }
                    GradientStop { position: 1; color: "transparent" }
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0; color: "transparent" }
                    GradientStop { position: 1; color: "black" }
                }
            }
            Rectangle { // the handle
                x: root.saturation * square.width - width / 2
                y: (1 - root.brightness) * square.height - height / 2
                width: Theme.get("Creator.picker.handle", 16)
                height: width
                radius: width / 2
                color: "transparent"
                border.width: Theme.get("Creator.picker.handleBorder", 2)
                border.color: root.brightness > 0.5 && root.saturation < 0.5 ? "black" : "white"
            }
            MouseArea {
                anchors.fill: parent
                function set(mouse) {
                    root.saturation = Math.max(0, Math.min(1, mouse.x / width))
                    root.brightness = 1 - Math.max(0, Math.min(1, mouse.y / height))
                    root.pick()
                }
                onPressed: mouse => set(mouse)
                onPositionChanged: mouse => set(mouse)
            }
        }

        component Bar: Rectangle {
            id: bar
            property real value
            signal moved(real value)
            width: root.squareSize
            height: root.barHeight
            radius: height / 2
            Rectangle {
                x: bar.value * (bar.width - width)
                anchors.verticalCenter: parent.verticalCenter
                width: bar.height + Theme.get("Creator.picker.barHandleExtra", 4)
                height: width
                radius: width / 2
                color: "transparent"
                border.width: Theme.get("Creator.picker.handleBorder", 2)
                border.color: Theme.textPrimary
            }
            MouseArea {
                anchors.fill: parent
                function set(mouse) { bar.moved(Math.max(0, Math.min(1, mouse.x / width))) }
                onPressed: mouse => set(mouse)
                onPositionChanged: mouse => set(mouse)
            }
        }

        Bar { // hue
            value: root.hue
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0 / 6; color: "#ff0000" }
                GradientStop { position: 1 / 6; color: "#ffff00" }
                GradientStop { position: 2 / 6; color: "#00ff00" }
                GradientStop { position: 3 / 6; color: "#00ffff" }
                GradientStop { position: 4 / 6; color: "#0000ff" }
                GradientStop { position: 5 / 6; color: "#ff00ff" }
                GradientStop { position: 6 / 6; color: "#ff0000" }
            }
            onMoved: value => { root.hue = Math.min(value, 0.999); root.pick() }
        }

        Bar { // see-through
            value: root.alpha
            color: "transparent"
            Checkerboard { anchors.fill: parent; radius: parent.radius; z: -1 }
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.hsva(root.hue, root.saturation, root.brightness, 0) }
                GradientStop { position: 1; color: Qt.hsva(root.hue, root.saturation, root.brightness, 1) }
            }
            border.width: Theme.get("Creator.picker.border", 1)
            border.color: Theme.divider
            onMoved: value => { root.alpha = value; root.pick() }
        }

        Row {
            spacing: Theme.get("Creator.picker.spacing", 12)
            Rectangle {
                width: Theme.get("Field.height", 41)
                height: width
                radius: Theme.checkboxRadius
                color: root.current
                Checkerboard { anchors.fill: parent; radius: parent.radius; z: -1; visible: root.alpha < 1 }
                border.width: Theme.get("Creator.picker.border", 1)
                border.color: Theme.divider
            }
            TextField {
                id: hex
                width: root.squareSize - x
                height: Theme.get("Field.height", 41)
                leftPadding: Theme.get("Creator.field.padding", 20)
                text: root.current.toString()
                color: Theme.fieldText
                selectionColor: Theme.accent
                selectedTextColor: Theme.textOnAccent
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontField
                background: Rectangle { radius: height / 2; color: Theme.field }
                onEditingFinished: {
                    const c = Qt.color(text.trim())
                    if (!Qt.colorEqual(c, root.current) && /^#([0-9a-f]{6}|[0-9a-f]{8})$/i.test(text.trim())) {
                        root.colour = c
                        root.aboutToShow() // takes the new colour apart into HSV
                        root.pick()
                    }
                }
            }
        }
    }
}
