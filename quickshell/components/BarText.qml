import QtQuick
import QtQuick.Layouts
import qs.services

// Bold bar label in the shared font.
Text {
    font.pixelSize: Theme.fontSize
    font.family: Theme.fontFamily
    font.bold: true
    Layout.rightMargin: 8
}
