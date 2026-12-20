import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.windows.settings

// Main settings window, opened from the gear icon in the bar.
PanelWindow {
    id: settingsWindow
    visible: Config.settingsVisible
    screen: Quickshell.screens[0]
    anchors { top: true; left: true }
    margins { top: 38; left: 48 }
    implicitWidth: 1040
    implicitHeight: 660
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    // Pages that have a real implementation; every other page shows a placeholder.
    readonly property var implementedPages: ["Bar Settings", "Dock Settings", "Material You", "Bluetooth", "Spotify"]

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#10131b"
        border.color: "#303746"
        border.width: 1
        clip: true

        RowLayout {
            anchors.fill: parent
            spacing: 0

            SettingsSidebar {
                Layout.preferredWidth: 176
                Layout.fillHeight: true
            }

            // Main settings content
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: "#11151e"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: Config.settingsPage
                            color: "#e4ebf5"
                            font.family: Theme.fontFamily
                            font.pixelSize: 15
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            width: 25; height: 25; radius: 4
                            color: closeArea.containsMouse ? "#343d4d" : "transparent"
                            Text { anchors.centerIn: parent; text: "×"; color: "#c6d0df"; font.pixelSize: 18 }
                            MouseArea { id: closeArea; anchors.fill: parent; hoverEnabled: true; onClicked: Config.settingsVisible = false }
                        }
                    }

                    BarPage { visible: Config.settingsPage === "Bar Settings" }
                    DockPage { visible: Config.settingsPage === "Dock Settings" }
                    MaterialPage { visible: Config.settingsPage === "Material You" }
                    BluetoothPage { visible: Config.settingsPage === "Bluetooth" }
                    SpotifyPage { visible: Config.settingsPage === "Spotify" }

                    // Remaining pages are placeholders until their individual modules are implemented.
                    ColumnLayout {
                        visible: settingsWindow.implementedPages.indexOf(Config.settingsPage) < 0
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Text {
                            text: Config.settingsPage + " settings will be added here."
                            color: "#9daabd"
                            font.family: Theme.fontFamily
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }
    }
}
