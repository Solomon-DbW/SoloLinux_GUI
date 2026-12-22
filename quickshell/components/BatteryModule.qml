import Quickshell.Io
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

RowLayout {
    id: batteryModule

    property int capacity: -1
    property string batteryStatus: "Unknown"
    readonly property bool charging: batteryStatus === "Charging"
    readonly property color statusColor: charging ? Theme.colCyan
        : capacity <= 20 ? Theme.colRed
        : capacity <= 35 ? Theme.colYellow
        : Theme.colFg
    readonly property string batteryIcon: charging ? ""
        : capacity <= 10 ? ""
        : capacity <= 25 ? ""
        : capacity <= 50 ? ""
        : capacity <= 75 ? ""
        : ""

    visible: capacity >= 0
    spacing: 4
    Layout.alignment: Qt.AlignVCenter

    function updateReading(line) {
        var fields = line.trim().split("|")
        var value = parseInt(fields[0], 10)
        if (fields.length !== 2 || !isFinite(value) || value < 0 || value > 100) {
            capacity = -1
            batteryStatus = "Unknown"
            return
        }
        capacity = value
        batteryStatus = fields[1]
    }

    Text {
        text: batteryModule.batteryIcon
        color: batteryModule.statusColor
        font.pixelSize: 16
        font.family: Theme.fontFamily
    }

    Text {
        text: batteryModule.capacity + "% "
        color: batteryModule.statusColor
        font.pixelSize: Theme.fontSize
        font.family: Theme.fontFamily
        font.bold: true
    }

    HoverHandler { id: batteryHover }
    ToolTip.visible: batteryHover.hovered
    ToolTip.text: batteryModule.capacity + "% — " + batteryModule.batteryStatus
    ToolTip.delay: 500

    Process {
        id: batteryReader
        command: ["sh", "-c",
            "for battery in /sys/class/power_supply/*; do " +
            "[ -r \"$battery/type\" ] || continue; " +
            "[ \"$(cat \"$battery/type\")\" = Battery ] || continue; " +
            "capacity=$(cat \"$battery/capacity\" 2>/dev/null) || continue; " +
            "status=$(cat \"$battery/status\" 2>/dev/null || printf Unknown); " +
            "printf '%s|%s\\n' \"$capacity\" \"$status\"; exit 0; " +
            "done; printf 'NA|Unknown\\n'"]
        stdout: SplitParser {
            onRead: data => batteryModule.updateReading(data)
        }
        stderr: SplitParser {
            onRead: data => console.warn("Could not read battery status:", data.trim())
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                batteryModule.capacity = -1
                batteryModule.batteryStatus = "Unknown"
                console.warn("Battery status query exited with status", exitCode)
            }
        }
        Component.onCompleted: running = true
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: if (!batteryReader.running) batteryReader.running = true
    }
}
