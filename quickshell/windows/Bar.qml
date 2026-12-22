import Quickshell
import QtQuick
import QtQuick.Layouts
import qs.services
import qs.components

// One bar per screen.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: bar
        required property var modelData
        screen: modelData

        property bool vertical: Config.barPosition === "Left" || Config.barPosition === "Right"

        anchors {
            top: Config.barPosition === "Top" || vertical
            bottom: Config.barPosition === "Bottom"
            left: Config.barPosition === "Left" || !vertical
            right: Config.barPosition === "Right" || !vertical
        }

        implicitWidth: vertical ? 30 : 0
        implicitHeight: vertical ? 0 : 30
        color: Theme.barBackground

        margins {
            top: 0
            bottom: 0
            left: 0
            right: 0
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.barBackground

            RowLayout {
                anchors.centerIn: parent
                width: bar.vertical ? parent.height : parent.width
                height: bar.vertical ? parent.width : parent.height
                rotation: bar.vertical ? 90 : 0
                spacing: 0

                Item { Layout.preferredWidth: 8 }

                Rectangle {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24
                    color: "transparent"

                    // Image {
                    //     anchors.fill: parent
                    //     source: Qt.resolvedUrl("../icons/tonybtw.png")
                    //     fillMode: Image.PreserveAspectFit
                    // }
                }

                Item { Layout.preferredWidth: 8 }

                BarButton {
                    Layout.preferredWidth: 25
                    Layout.preferredHeight: 24
                    icon: "󰏘"
                    iconSize: 17
                    onClicked: {
                        var sameScreen = Theme.editorScreen === bar.modelData
                        Theme.editorScreen = bar.modelData
                        Theme.colorEditorVisible = !(Theme.colorEditorVisible && sameScreen)
                    }
                }

                BarButton {
                    Layout.preferredWidth: 25
                    Layout.preferredHeight: 24
                    icon: "󰒓"
                    pointer: true
                    onClicked: Config.settingsVisible = !Config.settingsVisible
                }

                Repeater {
                    model: 9
                    WorkspaceButton {}
                }

                Separator {
                    Layout.leftMargin: 8
                }

                BarText {
                    text: SystemStats.currentLayout
                    color: Theme.layoutTextColor
                    Layout.leftMargin: 5
                    Layout.rightMargin: 5
                }

                Separator {
                    Layout.leftMargin: 2
                }

                BarText {
                    text: SystemStats.activeWindow
                    color: Theme.activeWindowTextColor
                    Layout.fillWidth: true
                    Layout.leftMargin: 8
                    Layout.rightMargin: 0
                    elide: Text.ElideRight
                    maximumLineCount: 1
                }

                BarText {
                    text: SystemStats.kernelVersion
                    color: Theme.kernelTextColor
                }

                Separator {}

                BarText {
                    text: "CPU: " + SystemStats.cpuUsage + "%"
                    color: Theme.cpuTextColor
                }

                Separator {}

                BarText {
                    text: "Mem: " + SystemStats.memUsage + "%"
                    color: Theme.memoryTextColor
                }

                Separator {}

                BarText {
                    text: "Disk: " + SystemStats.diskUsage + "%"
                    color: Theme.diskTextColor
                }

                Separator {}

                BarText {
                    text: "Vol: " + SystemStats.volumeLevel + "%"
                    color: Theme.volumeTextColor
                }

                Separator {}

                BarButton {
                    icon: "󰓇"
                    iconColor: SystemStats.spotifyPlaying ? "#8bd2a8" : Theme.colFg
                    hoverColor: "#263449"
                    pointer: true
                    tooltip: SystemStats.spotifyTrack + "   click to play/pause"
                    onClicked: SystemStats.toggleSpotify()
                }

                BarButton {
                    icon: "󰂯"
                    iconColor: SystemStats.bluetoothPowered ? "#8bd2ff" : "#778398"
                    hoverColor: "#263449"
                    pointer: true
                    tooltip: SystemStats.bluetoothStatus + "   click to toggle"
                    onClicked: SystemStats.toggleBluetooth()
                }

                BarClock {}

                Separator {
                    visible: batteryModule.visible
                }

                BatteryModule { id: batteryModule }

                Separator {
                    visible: batteryModule.visible
                    Layout.leftMargin: 0
                }

                PowerModule {}

                Item { Layout.preferredWidth: 8 }
            }
        }
    }
}
