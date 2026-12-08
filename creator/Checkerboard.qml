import QtQuick

// The checks behind a see-through colour, so its transparency shows. Rounded
// by `radius`; put it under the colour, same size.
Canvas {
    id: root
    property real radius: 0
    readonly property real check: Theme.get("Creator.checks.size", 6)
    readonly property color light: Theme.textPrimary
    readonly property color dark: Theme.textSecondary

    onPaint: {
        const ctx = getContext("2d")
        ctx.reset()
        ctx.beginPath()
        ctx.roundedRect(0, 0, width, height, radius, radius)
        ctx.clip()
        ctx.fillStyle = light
        ctx.fillRect(0, 0, width, height)
        ctx.fillStyle = dark
        for (let row = 0; row * check < height; ++row)
            for (let x = (row % 2) * check; x < width; x += 2 * check)
                ctx.fillRect(x, row * check, check, check)
    }
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    onRadiusChanged: requestPaint()
    onLightChanged: requestPaint()
    onDarkChanged: requestPaint()
}
