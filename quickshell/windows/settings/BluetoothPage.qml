import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Bluetooth controls.
ColumnLayout {
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 12

    Text { text: SystemStats.bluetoothStatus; color: "#d7e3f1"; font.family: Theme.fontFamily; font.pixelSize: 12 }
    RowLayout {
        Text { text: "Bluetooth power"; color: "#aab8ca"; font.family: Theme.fontFamily; Layout.fillWidth: true }
        Switch { checked: SystemStats.bluetoothPowered; onToggled: SystemStats.toggleBluetooth() }
    }
    Button { text: "Refresh status"; onClicked: SystemStats.refreshBluetooth() }
    Text { text: "Uses bluetoothctl. Pairing and device management can be added once the basic module is working."; color: "#778398"; font.family: Theme.fontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
}
