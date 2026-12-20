import QtQuick
import QtQuick.Controls.Basic
import qs.services

// Saturation/brightness square, hue and opacity sliders, and palette swatches.
Popup {
    id: pickerPopup
    x: parent.width - width
    y: parent.height + 4
    padding: 8
    background: Rectangle {
        color: "#191b1c"
        radius: 6
        border.color: "#454b63"
    }

    Column {
        id: picker
        spacing: 8

        function apply(h, sat, val, alpha) {
            Theme.editHue = h
            Theme.editSat = sat
            Theme.selectedColor = Qt.hsva(h, sat, val, alpha)
        }

        // Saturation (left to right) and brightness (bottom to top)
        Rectangle {
            width: 206
            height: 150
            color: Qt.hsva(Theme.editHue, 1, 1, 1)

            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#ffffffff" }
                    GradientStop { position: 1; color: "#00ffffff" }
                }
            }
            Rectangle {
                anchors.fill: parent
                gradient: Gradient {
                    GradientStop { position: 0; color: "#00000000" }
                    GradientStop { position: 1; color: "#ff000000" }
                }
            }
            Rectangle {
                width: 10
                height: 10
                radius: 5
                x: Theme.editSat * parent.width - 5
                y: (1 - Theme.selectedColor.hsvValue) * parent.height - 5
                color: "transparent"
                border.width: 2
                border.color: Theme.selectedColor.hsvValue > 0.6 ? "black" : "white"
            }
            MouseArea {
                anchors.fill: parent
                function choose(mouse) {
                    var sat = Math.max(0, Math.min(1, mouse.x / width))
                    var val = 1 - Math.max(0, Math.min(1, mouse.y / height))
                    picker.apply(Theme.editHue, sat, val, Theme.selectedColor.a)
                }
                onPressed: mouse => choose(mouse)
                onPositionChanged: mouse => choose(mouse)
            }
        }

        // Hue
        Rectangle {
            width: 206
            height: 16
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.000; color: "#ff0000" }
                GradientStop { position: 0.167; color: "#ffff00" }
                GradientStop { position: 0.333; color: "#00ff00" }
                GradientStop { position: 0.500; color: "#00ffff" }
                GradientStop { position: 0.667; color: "#0000ff" }
                GradientStop { position: 0.833; color: "#ff00ff" }
                GradientStop { position: 1.000; color: "#ff0000" }
            }
            Rectangle {
                width: 4
                height: parent.height
                x: Theme.editHue * parent.width - 2
                color: "white"
                border.color: "black"
            }
            MouseArea {
                anchors.fill: parent
                function choose(mouse) {
                    var h = Math.max(0, Math.min(0.999, mouse.x / width))
                    picker.apply(h, Theme.editSat, Theme.selectedColor.hsvValue, Theme.selectedColor.a)
                }
                onPressed: mouse => choose(mouse)
                onPositionChanged: mouse => choose(mouse)
            }
        }

        // Opacity
        Rectangle {
            width: 206
            height: 16
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Qt.rgba(Theme.selectedColor.r, Theme.selectedColor.g, Theme.selectedColor.b, 0) }
                GradientStop { position: 1; color: Qt.rgba(Theme.selectedColor.r, Theme.selectedColor.g, Theme.selectedColor.b, 1) }
            }
            border.color: "#454b63"
            Rectangle {
                width: 4
                height: parent.height
                x: Theme.selectedColor.a * parent.width - 2
                color: "white"
                border.color: "black"
            }
            MouseArea {
                anchors.fill: parent
                function choose(mouse) {
                    var alpha = Math.max(0, Math.min(1, mouse.x / width))
                    picker.apply(Theme.editHue, Theme.editSat, Theme.selectedColor.hsvValue, alpha)
                }
                onPressed: mouse => choose(mouse)
                onPositionChanged: mouse => choose(mouse)
            }
        }

        Grid {
            columns: 7
            spacing: 4

            Repeater {
                model: [
                    Theme.blueA, Theme.blueB, Theme.blueC, Theme.blueD, Theme.blueE, Theme.blueF, Theme.blueG,
                    Theme.brownA, Theme.brownB, Theme.brownC, Theme.brownD, Theme.brownE, Theme.brownF, Theme.brownG,
                    Theme.greyA, Theme.greyB, Theme.greyC, Theme.greyD, Theme.greyE, Theme.greyF, Theme.greyG,
                    Theme.colBg, Theme.colFg, Theme.colCyan, Theme.colPurple, Theme.colRed, Theme.colYellow, Theme.colBlue
                ]

                Rectangle {
                    required property color modelData
                    width: 26
                    height: 22
                    radius: 4
                    color: modelData
                    border.color: "#454b63"

                    MouseArea {
                        anchors.fill: parent
                        onClicked: Theme.selectedColor = parent.modelData
                    }
                }
            }
        }
    }
}
