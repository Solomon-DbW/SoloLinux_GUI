import QtQuick
import QtQuick.Layouts
import qs.services

// Navigation sidebar of the settings window.
Rectangle {
    color: "#090c12"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 5

        Text {
            text: "  Settings"
            color: "#e6edf7"
            font.family: Theme.fontFamily
            font.pixelSize: 15
            font.bold: true
            Layout.bottomMargin: 14
        }

        Repeater {
            model: [
                { section: "SYSTEM", items: ["System Info", "Disks", "About"] },
                { section: "APPEARANCE", items: ["Bar Settings", "Dock Settings", "Layout Presets", "Material You", "Night Light"] },
                { section: "FEATURES", items: ["Workspaces", "Notifications", "Weather", "Spotify", "API Keys"] },
                { section: "HARDWARE", items: ["Monitors", "Lock Screen", "Mouse", "Screen Prefs", "Sound", "Network", "Bluetooth"] }
            ]
            delegate: ColumnLayout {
                required property var modelData
                Layout.fillWidth: true
                spacing: 3

                Text {
                    text: modelData.section
                    color: "#778398"
                    font.family: Theme.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                    Layout.topMargin: 8
                    Layout.bottomMargin: 3
                }

                Repeater {
                    model: modelData.items
                    delegate: Rectangle {
                        required property string modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 27
                        radius: 4
                        color: Config.settingsPage === modelData ? "#243449" : navArea.containsMouse ? "#171e2a" : "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            text: Icons.forName(parent.modelData) + "   " + parent.modelData
                            color: Config.settingsPage === parent.modelData ? "#8bd2ff" : "#b6c0d0"
                            font.family: Theme.fontFamily
                            font.pixelSize: 10
                        }
                        MouseArea {
                            id: navArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Config.settingsPage = parent.modelData
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true }
        Text { text: "Quickshell settings"; color: "#566174"; font.pixelSize: 9; font.family: Theme.fontFamily }
    }
}
