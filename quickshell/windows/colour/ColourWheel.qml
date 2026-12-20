import QtQuick
import qs.services

// HSV colour wheel: hue around the circle, saturation outward.
Item {
    id: wheelArea

    Canvas {
        id: colourWheel
        anchors.fill: parent
        renderStrategy: Canvas.Immediate
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            if (!ctx || width <= 0 || height <= 0)
                return

            var pixels = ctx.createImageData(width, height)
            var cx = width / 2
            var cy = height / 2
            var radius = Math.min(width, height) / 2 - 2

            for (var py = 0; py < height; py++) {
                for (var px = 0; px < width; px++) {
                    var dx = px - cx
                    var dy = py - cy
                    var distance = Math.sqrt(dx * dx + dy * dy)
                    var i = (py * width + px) * 4

                    if (distance <= radius) {
                        var hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360
                        var rgb = Qt.hsva(hue / 360, distance / radius, 1, 1)
                        pixels.data[i] = Math.round(rgb.r * 255)
                        pixels.data[i + 1] = Math.round(rgb.g * 255)
                        pixels.data[i + 2] = Math.round(rgb.b * 255)
                        pixels.data[i + 3] = 255
                    } else {
                        pixels.data[i] = 0
                        pixels.data[i + 1] = 0
                        pixels.data[i + 2] = 0
                        pixels.data[i + 3] = 0
                    }
                }
            }
            ctx.putImageData(pixels, 0, 0)
        }

        Component.onCompleted: requestPaint()
    }

    MouseArea {
        anchors.fill: parent
        z: 2
        acceptedButtons: Qt.LeftButton
        hoverEnabled: true

        function chooseColour(px, py) {
            var cx = width / 2
            var cy = height / 2
            var radius = Math.min(width, height) / 2 - 2
            var dx = px - cx
            var dy = py - cy
            var distance = Math.min(Math.sqrt(dx * dx + dy * dy), radius)
            var hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360
            Theme.editHue = (hue % 360) / 360
            Theme.editSat = distance / radius
            Theme.selectedColor = Qt.hsva(Theme.editHue, Theme.editSat, 1, 1) // the colour shown on the wheel
        }

        onPressed: mouse => chooseColour(mouse.x, mouse.y)
        onPositionChanged: mouse => { if (pressed) chooseColour(mouse.x, mouse.y) }
    }
}
