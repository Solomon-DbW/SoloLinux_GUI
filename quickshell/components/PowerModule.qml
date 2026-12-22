import QtQuick
import qs.services

BarButton {
    icon: ""
    iconSize: 16
    pointer: true
    tooltip: "Power menu"
    onClicked: Config.launchBarApp("bash ~/.config/waybar/scripts/power.sh")
}
