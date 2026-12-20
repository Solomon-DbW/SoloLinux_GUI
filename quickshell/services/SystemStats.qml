pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick

// Live system information: kernel, CPU, memory, disk, volume, active window,
// Spotify and Bluetooth state.
Singleton {
    id: root

    // Touching any SystemStats property instantiates the singleton; this makes that explicit.
    function init() {}

    property string kernelVersion: "Linux"
    property int cpuUsage: 0
    property int memUsage: 0
    property int diskUsage: 0
    property int volumeLevel: 0
    property string activeWindow: "Window"
    property string currentLayout: "Tile"

    property string spotifyTrack: "Spotify"
    property bool spotifyPlaying: false
    property bool bluetoothPowered: false
    property string bluetoothStatus: "Bluetooth"

    // CPU tracking
    property var lastCpuIdle: 0
    property var lastCpuTotal: 0

    function toggleSpotify() {
        spotifyToggleProc.running = true
        spotifyMetadataProc.running = true
        spotifyStatusProc.running = true
    }

    function refreshSpotify() {
        spotifyMetadataProc.running = true
        spotifyStatusProc.running = true
    }

    function toggleBluetooth() {
        bluetoothToggleProc.running = true
        bluetoothInfoProc.running = true
    }

    function refreshBluetooth() {
        bluetoothInfoProc.running = true
    }

    // Kernel version
    Process {
        id: kernelProc
        command: ["uname", "-r"]
        stdout: SplitParser {
            onRead: data => {
                if (data) root.kernelVersion = data.trim()
            }
        }
        Component.onCompleted: running = true
    }

    // CPU usage
    Process {
        id: cpuProc
        command: ["sh", "-c", "head -1 /proc/stat"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var parts = data.trim().split(/\s+/)
                var user = parseInt(parts[1]) || 0
                var nice = parseInt(parts[2]) || 0
                var system = parseInt(parts[3]) || 0
                var idle = parseInt(parts[4]) || 0
                var iowait = parseInt(parts[5]) || 0
                var irq = parseInt(parts[6]) || 0
                var softirq = parseInt(parts[7]) || 0

                var total = user + nice + system + idle + iowait + irq + softirq
                var idleTime = idle + iowait

                if (root.lastCpuTotal > 0) {
                    var totalDiff = total - root.lastCpuTotal
                    var idleDiff = idleTime - root.lastCpuIdle
                    if (totalDiff > 0) {
                        root.cpuUsage = Math.round(100 * (totalDiff - idleDiff) / totalDiff)
                    }
                }
                root.lastCpuTotal = total
                root.lastCpuIdle = idleTime
            }
        }
        Component.onCompleted: running = true
    }

    // Memory usage
    Process {
        id: memProc
        command: ["sh", "-c", "free | grep Mem"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var parts = data.trim().split(/\s+/)
                var total = parseInt(parts[1]) || 1
                var used = parseInt(parts[2]) || 0
                root.memUsage = Math.round(100 * used / total)
            }
        }
        Component.onCompleted: running = true
    }

    // Disk usage
    Process {
        id: diskProc
        command: ["sh", "-c", "df / | tail -1"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var parts = data.trim().split(/\s+/)
                var percentStr = parts[4] || "0%"
                root.diskUsage = parseInt(percentStr.replace('%', '')) || 0
            }
        }
        Component.onCompleted: running = true
    }

    // Volume level (wpctl for PipeWire)
    Process {
        id: volProc
        command: ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var match = data.match(/Volume:\s*([\d.]+)/)
                if (match) {
                    root.volumeLevel = Math.round(parseFloat(match[1]) * 100)
                }
            }
        }
        Component.onCompleted: running = true
    }

    // Active window title and state, from a single query
    Process {
        id: windowProc
        command: ["sh", "-c", "hyprctl activewindow -j | jq -c '{title: (.title // \"\"), floating: .floating, fullscreen: .fullscreen}'"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                var info = JSON.parse(data)
                root.activeWindow = info.title
                // fullscreen: 0 none, 1 maximised, 2 fullscreen, 3 both
                if (info.fullscreen >= 2) root.currentLayout = "Fullscreen"
                else if (info.fullscreen === 1) root.currentLayout = "Maximised"
                else if (info.floating) root.currentLayout = "Floating"
                else root.currentLayout = "Tiled"
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: spotifyMetadataProc
        command: ["sh", "-c", "playerctl -p spotify metadata --format '{{artist}}   {{title}}' 2>/dev/null || echo 'Spotify not running'"]
        stdout: SplitParser { onRead: data => { if (data) root.spotifyTrack = data.trim() } }
        Component.onCompleted: running = true
    }
    Process {
        id: spotifyStatusProc
        command: ["sh", "-c", "playerctl -p spotify status 2>/dev/null || echo Stopped"]
        stdout: SplitParser { onRead: data => { if (data) root.spotifyPlaying = data.trim() === "Playing" } }
        Component.onCompleted: running = true
    }
    Process {
        id: spotifyToggleProc
        command: ["playerctl", "-p", "spotify", "play-pause"]
    }
    Process {
        id: bluetoothInfoProc
        command: ["sh", "-c", "bluetoothctl show 2>/dev/null | grep -E 'Powered:' | head -1"]
        stdout: SplitParser {
            onRead: data => {
                if (!data) return
                root.bluetoothPowered = data.indexOf("yes") !== -1
                root.bluetoothStatus = root.bluetoothPowered ? "Bluetooth On" : "Bluetooth Off"
            }
        }
        Component.onCompleted: running = true
    }
    Process {
        id: bluetoothToggleProc
        command: ["sh", "-c", "bluetoothctl power " + (root.bluetoothPowered ? "off" : "on")]
    }

    // Slow timer for system stats
    Timer {
        interval: 2000
        running: true
        repeat: true
        onTriggered: {
            cpuProc.running = true
            memProc.running = true
            diskProc.running = true
            volProc.running = true
            spotifyMetadataProc.running = true
            spotifyStatusProc.running = true
            bluetoothInfoProc.running = true
        }
    }

    // Update window title/state on Hyprland events. The short delay groups
    // bursts, and retries if the previous query is still running.
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            windowDebounce.start()
        }
    }

    Timer {
        id: windowDebounce
        interval: 50
        onTriggered: {
            if (windowProc.running) start()
            else windowProc.running = true
        }
    }
}
