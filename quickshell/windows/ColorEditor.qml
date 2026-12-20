import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services
import qs.windows.colour

// Bar colour customiser, opened from the palette icon in the bar.
PanelWindow {
    id: colorEditor
    visible: Theme.colorEditorVisible
    screen: Theme.editorScreen ?? Quickshell.screens[0]
    anchors {
        top: true
        left: true
    }
    margins {
        top: 36
        left: 8
    }
    implicitWidth: 390
    implicitHeight: 495
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Rectangle {
        anchors.fill: parent
        color: "#202332"
        radius: 10
        border.color: "#454b63"
        border.width: 1

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            Text {
                text: "BAR COLOUR CUSTOMISER"
                color: "#edf6fd"
                font.family: Theme.fontFamily
                font.pixelSize: 14
                font.bold: true
            }

            ComboBox {
                id: targetSelector
                Layout.fillWidth: true
                model: [
                    "Background", "Active workspace text",
                    "Occupied workspace text", "Empty workspace text",
                    "Active workspace underline", "Inactive workspace underline",
                    "Layout text", "Active window title", "Kernel text",
                    "CPU text", "Memory text", "Disk text", "Volume text",
                    "Clock text", "Separators"
                ]
                currentIndex: model.indexOf(Theme.selectedTarget)
                onActivated: Theme.selectedTarget = currentText
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 12

                ColourWheel {
                    Layout.preferredWidth: 220
                    Layout.preferredHeight: 220
                    Layout.minimumWidth: 220
                    Layout.minimumHeight: 220
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 58
                        radius: 6
                        color: Theme.selectedColor
                        border.color: "#ffffff"

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: pickerPopup.open()
                        }

                        ColourPickerPopup { id: pickerPopup }
                    }

                    Text {
                        text: "Click box for picker"
                        color: "#c2c9cc"
                        font.family: Theme.fontFamily
                        font.pixelSize: 11
                    }

                    TextField {
                        id: hexField
                        Layout.fillWidth: true
                        text: Theme.selectedColor.toString()
                        placeholderText: "#RRGGBB or #AARRGGBB"
                        color: "#edf6fd"
                        background: Rectangle {
                            color: "#191b1c"
                            radius: 4
                            border.color: hexField.activeFocus ? "#58aff0" : "#454b63"
                        }
                        onAccepted: {
                            var candidate = text.trim()
                            if (/^#[0-9a-fA-F]{6}$/.test(candidate) ||
                                /^#[0-9a-fA-F]{8}$/.test(candidate))
                                Theme.selectedColor = candidate
                            text = Qt.binding(() => Theme.selectedColor.toString())
                        }
                    }

                    Button {
                        text: "Reset element"
                        Layout.fillWidth: true
                        onClicked: Theme.selectedColor = Theme.defaultColors[Theme.selectedTarget]
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: "Brightness"
                    color: "#c2c9cc"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Slider {
                    Layout.fillWidth: true
                    from: 0
                    to: 1
                    value: Theme.selectedColor.hsvValue
                    onMoved: Theme.selectedColor = Qt.hsva(Theme.editHue, Theme.editSat, value, Theme.selectedColor.a)
                }
            }

            Text {
                text: "Select an element, then click or drag on the wheel. Changes apply immediately."
                color: "#9ba3a8"
                font.family: Theme.fontFamily
                font.pixelSize: 10
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }

    onVisibleChanged: {
        if (visible) {
            Theme.selectedTarget = targetSelector.currentText
            Theme.selectedColor = Theme.colorForTarget(Theme.selectedTarget)
            Theme.syncPicker()
        }
    }
}
