import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Dock behaviour and appearance.
ColumnLayout {
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 13

    Text { text: "Dock behaviour and appearance"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 11 }
    RowLayout {
        Layout.fillWidth: true
        Text { text: "Enable dock"; color: "#d7e3f1"; font.family: Theme.fontFamily; Layout.fillWidth: true }
        Switch { checked: Config.dockEnabled; onToggled: { Config.dockEnabled = checked; Config.saveExtraSettings() } }
    }
    RowLayout {
        Layout.fillWidth: true
        Text { text: "Auto-hide"; color: "#d7e3f1"; font.family: Theme.fontFamily; Layout.fillWidth: true }
        Switch { checked: Config.dockAutoHide; onToggled: { Config.dockAutoHide = checked; Config.saveExtraSettings() } }
    }
    Text { text: "Indicator style"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    ComboBox {
        Layout.fillWidth: true
        model: ["Pill", "Dot", "Line", "None"]
        currentIndex: model.indexOf(Config.dockIndicatorStyle)
        onActivated: { Config.dockIndicatorStyle = currentText; Config.saveExtraSettings() }
    }
    Text { text: "Icon scale: " + Math.round(Config.dockIconScale * 100) + "%"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    Slider {
        Layout.fillWidth: true; from: 0.65; to: 1.6; value: Config.dockIconScale
        onMoved: { Config.dockIconScale = value; Config.saveExtraSettings() }
    }
    Text { text: "Spacing: " + Config.dockSpacing + " px"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    Slider {
        Layout.fillWidth: true; from: 2; to: 24; stepSize: 1; value: Config.dockSpacing
        onMoved: { Config.dockSpacing = Math.round(value); Config.saveExtraSettings() }
    }
    Text { text: "Alignment"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    ComboBox {
        Layout.fillWidth: true
        model: ["Left", "Center", "Right"]
        currentIndex: model.indexOf(Config.dockAlignment)
        onActivated: { Config.dockAlignment = currentText; Config.saveExtraSettings() }
    }
    Text { text: "The dock preview appears at the bottom of the screen. Auto-hide is saved as a preference; hover-triggered hiding is not yet wired."; color: "#778398"; font.family: Theme.fontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
}
