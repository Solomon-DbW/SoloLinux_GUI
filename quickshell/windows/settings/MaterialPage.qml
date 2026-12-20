import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Wallpaper-derived colour palette (Material You / Matugen).
ColumnLayout {
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 12

    Text { text: "Wallpaper-derived colour palette"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 11 }
    Text { text: "Choose a palette preset, or run matugen against a wallpaper. Preset palettes apply directly to the bar."; color: "#778398"; font.family: Theme.fontFamily; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
    Text { text: "Appearance mode"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    ComboBox {
        Layout.fillWidth: true; model: ["Dark", "Light"]
        currentIndex: model.indexOf(Theme.materialMode)
        onActivated: { Theme.materialMode = currentText; Theme.applyMaterialPalette(Theme.materialPalette) }
    }
    Text { text: "Colour scheme"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    ComboBox {
        Layout.fillWidth: true
        model: ["Tonal Spot", "Vibrant", "Expressive", "Fruit Salad", "Rainbow", "Monochrome"]
        currentIndex: model.indexOf(Theme.materialScheme)
        onActivated: { Theme.materialScheme = currentText; Config.saveExtraSettings() }
    }
    Text { text: "Preset palette"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    RowLayout {
        Layout.fillWidth: true
        Repeater {
            model: ["Blue", "Purple", "Green", "Orange"]
            delegate: Rectangle {
                required property string modelData
                Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 5
                color: Theme.materialPalettes[modelData][3]
                border.width: Theme.materialPalette === modelData ? 2 : 1
                border.color: Theme.materialPalette === modelData ? "#ffffff" : "#3b4657"
                Text { anchors.centerIn: parent; text: parent.modelData; color: "white"; font.family: Theme.fontFamily; font.pixelSize: 9 }
                MouseArea { anchors.fill: parent; onClicked: Theme.applyMaterialPalette(parent.modelData) }
            }
        }
    }
    TextField {
        Layout.fillWidth: true
        text: Theme.wallpaperPath
        placeholderText: "/path/to/wallpaper.png"
        onTextEdited: Theme.wallpaperPath = text
    }
    RowLayout {
        Layout.fillWidth: true
        Button {
            text: "Generate from wallpaper"
            enabled: Theme.wallpaperPath.length > 0
            onClicked: { Config.saveExtraSettings(); Theme.generateMatugenPalette() }
        }
        Item { Layout.fillWidth: true }
        Button { text: "Save"; onClicked: Config.saveExtraSettings() }
    }
    Text { text: "Install matugen and use the included template. Wallpaper palettes are applied to the bar automatically; changing a wallpaper through the supplied script regenerates the theme."; color: "#778398"; font.family: Theme.fontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
}
