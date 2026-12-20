import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Bottom dock. In auto-hide mode a slim reveal strip remains available.
PanelWindow {
    id: dockWindow
    visible: Config.dockEnabled
    screen: Quickshell.screens[0]
    anchors { bottom: true; left: true; right: true }
    margins { bottom: 6 }
    implicitHeight: Config.dockAutoHide && !dockHover.containsMouse ? 8 : 72
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

    Process {
        id: dockLaunch
        command: ["sh", "-c", "true"]
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: Math.min(parent.width - 24, 590)
        height: parent.height
        radius: 13
        color: "#d9161b26"
        border.color: "#554b5a70"
        opacity: dockHover.containsMouse ? 1.0 : (Config.dockAutoHide ? 0.22 : 0.96)

        MouseArea {
            id: dockHover
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.NoButton
        }

        RowLayout {
            anchors.verticalCenter: parent.verticalCenter
            anchors.horizontalCenter: Config.dockAlignment === "Center" ? parent.horizontalCenter : undefined
            anchors.left: Config.dockAlignment === "Left" ? parent.left : undefined
            anchors.right: Config.dockAlignment === "Right" ? parent.right : undefined
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: Config.dockSpacing

            Repeater {
                // Bottom-dock launchers mirror the applications and
                // commands in hypr_modules/keybindings.conf.
                model: [
                    { label: "Rofi · Super+R", glyph: "󰀻", command: "~/.config/rofi/launchers/type-2/launcher.sh" },
                    { label: "Terminal · Super+S", glyph: "󰆍", command: "kitty" },
                    { label: "Emacs · Super+E", glyph: "ξ", command: "emacs --init-directory ~/.config/emacs" },
                    { label: "Brave · Super+B", glyph: "󰖟", command: "brave | firefox" },
                    { label: "Blender · Super+Shift+B", glyph: "󰂫", command: "blender" },
                    { label: "VS Code · Super+V", glyph: "󰨞", command: "code-insiders" },
                    { label: "Files · Super+F", glyph: "󰉋", command: "nautilus" },
                    { label: "KiCad · Super+K", glyph: "Ki", command: "kicad" },
                    { label: "Digital · Super+D", glyph: "󰍹", command: "~/Downloads/Digital/Digital.sh" },
                    { label: "Waypaper · Super+W", glyph: "󰸉", command: "waypaper" },
                    { label: "Bluetooth Manager", glyph: "", command: "blueman-manager"},
                    { label: "Spotify", glyph: "󰓇", command: "spotify" }
                ]
                delegate: Rectangle {
                    required property var modelData
                    Layout.preferredWidth: 38 * Config.dockIconScale
                    Layout.preferredHeight: 38 * Config.dockIconScale
                    radius: 9
                    color: dockIconArea.containsMouse ? "#40536b" : "#263244"

                    Text {
                        anchors.centerIn: parent
                        text: parent.modelData.glyph
                        color: "#e4edf8"
                        font.pixelSize: 20 * Config.dockIconScale
                    }
                    MouseArea {
                        id: dockIconArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            dockLaunch.command = ["sh", "-c", parent.modelData.command]
                            dockLaunch.running = true
                        }
                    }
                    ToolTip.visible: dockIconArea.containsMouse
                    ToolTip.text: modelData.label
                }
            }
        }
    }
}
