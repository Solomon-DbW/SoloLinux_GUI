import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic

ShellRoot {
    id: root

    Overview {} // Workspace overview

    // Theme colors
    property color colBg: "#1a1b26"
    property color colFg: "#a9b1d6"
    property color colMuted: "#444b6a"
    property color colCyan: "#0db9d7"
    property color colPurple: "#ad8ee6"
    property color colRed: "#f7768e"
    property color colYellow: "#e0af68"
    property color colBlue: "#7aa2f7"

    // Blue colour palette


    property color blueA: "#edf6fd"
    property color blueB: "#a7d3f7"
    property color blueC: "#58aff0"
    property color blueD: "#358dca"
    property color blueE: "#256897"
    property color blueF: "#154363"
    property color blueG: "#072134"

    // Brown colour palette

    property color brownA: "#fef9f7"
    property color brownB: "#f7c8ab"
    property color brownC: "#f29150"
    property color brownD: "#c87134"
    property color brownE: "#975425"
    property color brownF: "#635615"
    property color brownG: "#371b07"

    // Grey colour palette
    property color greyA: "#edeff0"
    property color greyB: "#c2c9cc"
    property color greyC: "#9ba3a8"
    property color greyD: "#7b8285"
    property color greyE: "#595f61"
    property color greyF: "#383b3d"
    property color greyG: "#191b1c"

 

    // Individually customisable bar element colours
    property color barBackground: colBg
    property color workspaceActive: blueB
    property color workspaceOccupied: blueD
    property color workspaceEmpty: greyF
    property color workspaceIndicatorActive: blueB
    property color workspaceIndicatorInactive: greyG
    property color layoutTextColor: blueC
    property color activeWindowTextColor: blueA
    property color kernelTextColor: blueA
    property color cpuTextColor: blueD
    property color memoryTextColor: blueA
    property color diskTextColor: blueD
    property color volumeTextColor: blueA
    property color clockTextColor: blueD
    property color separatorColor: blueE
    property color selectedColor: "#1a1b26"
    property string selectedTarget: "Background"
    property bool colorEditorVisible: false
    property var editorScreen: null

    // Colour picker state (kept separately so hue survives very dark colours)
    property real editHue: 0
    property real editSat: 0

    // Element name -> property name
    readonly property var targetKeys: ({
        "Background": "barBackground",
        "Active workspace text": "workspaceActive",
        "Occupied workspace text": "workspaceOccupied",
        "Empty workspace text": "workspaceEmpty",
        "Active workspace underline": "workspaceIndicatorActive",
        "Inactive workspace underline": "workspaceIndicatorInactive",
        "Layout text": "layoutTextColor",
        "Active window title": "activeWindowTextColor",
        "Kernel text": "kernelTextColor",
        "CPU text": "cpuTextColor",
        "Memory text": "memoryTextColor",
        "Disk text": "diskTextColor",
        "Volume text": "volumeTextColor",
        "Clock text": "clockTextColor",
        "Separators": "separatorColor"
    })
    property var defaultColors: ({})
    property bool settingsLoaded: false

    function colorForTarget(target) {
        return root[targetKeys[target] ?? "barBackground"]
    }

    function setTargetColor(target, value) {
        var key = targetKeys[target]
        if (!key || Qt.colorEqual(root[key], value))
            return
        root[key] = value
        saveTimer.restart()
    }

    function syncPicker() {
        // Black and grey have no hue of their own, so keep the previous one
        if (selectedColor.hsvValue > 0) {
            editSat = selectedColor.hsvSaturation
            if (selectedColor.hsvHue >= 0)
                editHue = selectedColor.hsvHue
        }
    }

    function loadColors() {
        for (var target in targetKeys)
            defaultColors[target] = String(root[targetKeys[target]])

        var text = settingsFile.text()
        if (text) {
            try {
                var saved = JSON.parse(text)
                for (var name in saved) {
                    if (targetKeys[name] && /^#([0-9a-fA-F]{6}|[0-9a-fA-F]{8})$/.test(saved[name]))
                        root[targetKeys[name]] = saved[name]
                }
            } catch (e) {
                console.warn("Ignoring unreadable colour settings:", e)
            }
        }
        settingsLoaded = true
    }

    // Only changed colours are saved, so editing a default above still works
    function saveColors() {
        var changed = {}
        for (var target in targetKeys) {
            var current = String(root[targetKeys[target]])
            if (current !== defaultColors[target])
                changed[target] = current
        }
        settingsFile.setText(JSON.stringify(changed, null, 2))
    }


    // Bar layout settings. Module groups are persisted independently of colours.
    property string barPosition: "Top"
    property string settingsPage: "Bar Settings"
    property bool settingsVisible: false
    property bool layoutLoaded: false
    property var moduleGroups: ({
        left: ["Launcher", "Calendar", "Memory", "System Group", "Bluetooth"],
        center: ["Workspaces", "Notifications", "Notepad"],
        right: ["Equalizer", "Volume", "Clipboard", "Power Group", "Spotify"],
        inactive: [],
        dockL: ["Weather"],
        dockR: ["Power", "Media", "Tray"]
    })

    // Spotify, Bluetooth, Material You and dock configuration.
    property string spotifyTrack: "Spotify"
    property bool spotifyPlaying: false
    property bool bluetoothPowered: false
    property string bluetoothStatus: "Bluetooth"
    property bool dockEnabled: true
    property bool dockAutoHide: false
    property real dockIconScale: 1.0
    property string dockAlignment: "Center"
    property string dockIndicatorStyle: "Pill"
    property int dockSpacing: 10
    property string materialMode: "Dark"
    property string materialScheme: "Tonal Spot"
    property string materialPalette: "Blue"
    property string wallpaperPath: ""
    property var materialPalettes: ({
        "Blue": ["#edf6fd", "#a7d3f7", "#58aff0", "#358dca", "#256897", "#154363", "#072134"],
        "Purple": ["#f5efff", "#dbc8ff", "#b69af5", "#9475d5", "#7155b5", "#503a87", "#30234f"],
        "Green": ["#eff8f0", "#c6e9c9", "#91d49a", "#5cae70", "#398652", "#245e39", "#143b24"],
        "Orange": ["#fff4e9", "#ffd7b0", "#ffb978", "#e9954e", "#bd7135", "#854b25", "#512b15"]
    })

    // Nerd Font symbols used by the settings navigation and module cards.
    function moduleIcon(name) {
        const icons = {
            "Launcher": "",
            "Calendar": "",
            "Memory": "",
            "System Group": "",
            "Bluetooth": "",
            "Workspaces": "",
            "Notifications": "",
            "Notepad": "",
            "Equalizer": "",
            "Volume": "",
            "Clipboard": "",
            "Power Group": "",
            "Spotify": "",
            "Weather": "",
            "Power": "",
            "Media": "",
            "Tray": "",
            "Bar Settings": "",
            "Dock Settings": "",
            "Material You": "",
            "System Info": "",
            "Disks": "",
            "About": "",
            "Layout Presets": "",
            "Night Light": "",
            "API Keys": "",
            "Monitors": "",
            "Lock Screen": "",
            "Mouse": "",
            "Screen Prefs": "",
            "Sound": "",
            "Network": ""
        }
        return icons[name] || ""
    }

    function saveExtraSettings() {
        extraSettingsFile.setText(JSON.stringify({
            dockEnabled: dockEnabled, dockAutoHide: dockAutoHide,
            dockIconScale: dockIconScale, dockAlignment: dockAlignment,
            dockIndicatorStyle: dockIndicatorStyle, dockSpacing: dockSpacing,
            materialMode: materialMode, materialScheme: materialScheme,
            materialPalette: materialPalette, wallpaperPath: wallpaperPath
        }, null, 2))
    }

    function loadExtraSettings() {
        var raw = extraSettingsFile.text()
        if (!raw) return
        try {
            var cfg = JSON.parse(raw)
            if (cfg.dockEnabled !== undefined) dockEnabled = cfg.dockEnabled
            if (cfg.dockAutoHide !== undefined) dockAutoHide = cfg.dockAutoHide
            if (cfg.dockIconScale !== undefined) dockIconScale = cfg.dockIconScale
            if (cfg.dockAlignment) dockAlignment = cfg.dockAlignment
            if (cfg.dockIndicatorStyle) dockIndicatorStyle = cfg.dockIndicatorStyle
            if (cfg.dockSpacing !== undefined) dockSpacing = cfg.dockSpacing
            if (cfg.materialMode) materialMode = cfg.materialMode
            if (cfg.materialScheme) materialScheme = cfg.materialScheme
            if (cfg.materialPalette) materialPalette = cfg.materialPalette
            if (cfg.wallpaperPath) wallpaperPath = cfg.wallpaperPath
        } catch (e) { console.warn("Could not load extra settings:", e) }
    }

    function applyMaterialPalette(name) {
        var palette = materialPalettes[name]
        if (!palette) return
        materialPalette = name
        blueA = palette[0]; blueB = palette[1]; blueC = palette[2]
        blueD = palette[3]; blueE = palette[4]; blueF = palette[5]; blueG = palette[6]
        if (materialMode === "Dark") {
            barBackground = palette[6]
            workspaceActive = palette[1]
            workspaceOccupied = palette[3]
            workspaceEmpty = palette[5]
            workspaceIndicatorActive = palette[1]
            workspaceIndicatorInactive = palette[6]
            layoutTextColor = palette[2]
            activeWindowTextColor = palette[0]
            kernelTextColor = palette[0]
            cpuTextColor = palette[3]
            memoryTextColor = palette[0]
            diskTextColor = palette[3]
            volumeTextColor = palette[0]
            clockTextColor = palette[2]
            separatorColor = palette[4]
        } else {
            barBackground = palette[0]
            workspaceActive = palette[4]
            workspaceOccupied = palette[3]
            workspaceEmpty = palette[5]
            workspaceIndicatorActive = palette[4]
            workspaceIndicatorInactive = palette[1]
            layoutTextColor = palette[5]
            activeWindowTextColor = palette[6]
            kernelTextColor = palette[6]
            cpuTextColor = palette[4]
            memoryTextColor = palette[6]
            diskTextColor = palette[4]
            volumeTextColor = palette[6]
            clockTextColor = palette[5]
            separatorColor = palette[2]
        }
        saveColors()
        saveExtraSettings()
    }

    function loadMatugenPalette() {
        var paletteText = matugenColorsFile.text()
        if (!paletteText) {
            console.warn("Matugen palette not found. Generate it with matugen image.")
            return
        }
        try {
            var p = JSON.parse(paletteText)
            // Matugen template emits resolved Material Design 3 hex values.
            colBg = p.surface
            colFg = p.on_surface
            colMuted = p.outline
            colCyan = p.primary
            colPurple = p.secondary
            colRed = p.error
            colYellow = p.tertiary
            colBlue = p.primary

            blueA = p.on_surface
            blueB = p.primary
            blueC = p.secondary
            blueD = p.tertiary
            blueE = p.outline
            blueF = p.surface_variant
            blueG = p.surface

            if (materialMode === "Dark") {
                barBackground = p.surface
                workspaceActive = p.primary
                workspaceOccupied = p.secondary
                workspaceEmpty = p.surface_variant
                workspaceIndicatorActive = p.primary
                workspaceIndicatorInactive = p.outline
                layoutTextColor = p.tertiary
                activeWindowTextColor = p.on_surface
                kernelTextColor = p.on_surface
                cpuTextColor = p.primary
                memoryTextColor = p.on_surface
                diskTextColor = p.secondary
                volumeTextColor = p.on_surface
                clockTextColor = p.tertiary
                separatorColor = p.outline
            } else {
                barBackground = p.surface
                workspaceActive = p.primary
                workspaceOccupied = p.secondary
                workspaceEmpty = p.surface_variant
                workspaceIndicatorActive = p.primary
                workspaceIndicatorInactive = p.outline
                layoutTextColor = p.tertiary
                activeWindowTextColor = p.on_surface
                kernelTextColor = p.on_surface
                cpuTextColor = p.primary
                memoryTextColor = p.on_surface
                diskTextColor = p.secondary
                volumeTextColor = p.on_surface
                clockTextColor = p.tertiary
                separatorColor = p.outline
            }
            materialPalette = "Matugen"
            console.info("Applied Matugen wallpaper palette.")
        } catch (e) {
            console.warn("Could not parse Matugen palette:", e)
        }
    }

    function generateMatugenPalette() {
        if (!wallpaperPath) {
            console.warn("Choose a wallpaper before generating a Matugen palette.")
            return
        }
        matugenProc.command = ["matugen", "image", wallpaperPath,
            "--mode", materialMode.toLowerCase(),
            "--type", materialScheme.toLowerCase().replace(/ /g, "-").replace(/^/, "scheme-"), "--prefer", "saturation"]
        matugenProc.running = true
    }

    function loadLayout() {
        var savedText = layoutFile.text()
        if (savedText) {
            try {
                var saved = JSON.parse(savedText)
                if (["Top", "Bottom", "Left", "Right"].indexOf(saved.position) !== -1)
                    barPosition = saved.position
                if (saved.groups && typeof saved.groups === "object") {
                    var keys = ["left", "center", "right", "inactive", "dockL", "dockR"]
                    var restored = {}
                    for (var i = 0; i < keys.length; i++)
                        restored[keys[i]] = Array.isArray(saved.groups[keys[i]]) ? saved.groups[keys[i]] : []
                    moduleGroups = restored
                }
            } catch (e) {
                console.warn("Ignoring unreadable bar layout settings:", e)
            }
        }
        layoutLoaded = true
    }

    function saveLayout() {
        layoutFile.setText(JSON.stringify({ position: barPosition, groups: moduleGroups }, null, 2))
    }

    function moveModule(moduleName, destination) {
        if (!moduleName || !moduleGroups[destination])
            return
        var updated = {}
        var keys = ["left", "center", "right", "inactive", "dockL", "dockR"]
        for (var i = 0; i < keys.length; i++)
            updated[keys[i]] = moduleGroups[keys[i]].filter(name => name !== moduleName)
        updated[destination] = updated[destination].concat([moduleName])
        moduleGroups = updated
        saveLayout()
    }

    function setBarPosition(position) {
        if (["Top", "Bottom", "Left", "Right"].indexOf(position) < 0)
            return
        barPosition = position
        saveLayout()
    }

    FileView {
        id: settingsFile
        path: Quickshell.statePath("bar-colours.json")
        blockLoading: true
        printErrors: false // the file does not exist on first run
        onSaveFailed: error => console.warn("Could not save colours:", error)
    }

    FileView {
        id: layoutFile
        path: Quickshell.statePath("bar-layout.json")
        blockLoading: true
        printErrors: false
        onSaveFailed: error => console.warn("Could not save bar layout:", error)
    }

    FileView {
        id: extraSettingsFile
        path: Quickshell.statePath("bar-extra-settings.json")
        blockLoading: true
        printErrors: false
    }

    // Palette generated by Matugen from the current wallpaper.
    FileView {
        id: matugenColorsFile
        path: Quickshell.env("HOME") + "/.config/quickshell/matugen-colors.json"
        blockLoading: true
        printErrors: false
        // matugen rewrites this file whenever the wallpaper changes
        watchChanges: true
        onFileChanged: reload()
        // Skip the initial load; Component.onCompleted applies it after settings are read.
        onLoaded: if (root.settingsLoaded) root.loadMatugenPalette()
    }

    IpcHandler {
        target: "shell"
        function reloadTheme(): void { root.loadMatugenPalette() }
        function setWallpaper(path: string): void {
            root.wallpaperPath = path
            root.saveExtraSettings()
            root.loadMatugenPalette()
        }
    }

    // Launch applications from the bar using the same commands as the
    // user's Hyprland keybindings.
    function launchBarApp(command) {
        appLauncherProc.command = ["sh", "-lc", command]
        appLauncherProc.running = true
    }

    Process {
        id: appLauncherProc
        command: ["sh", "-lc", "true"]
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
    Process {
        id: matugenProc
        command: ["matugen", "image", root.wallpaperPath,
            "--mode", root.materialMode.toLowerCase(),
            "--type", root.materialScheme.toLowerCase().replace(/ /g, "-").replace(/^/, "scheme-"), "--prefer", "saturation"]
        stdout: SplitParser { onRead: data => { if (data) console.info(data.trim()) } }
        stderr: SplitParser { onRead: data => { if (data) console.warn(data.trim()) } }
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                root.loadMatugenPalette()
            else
                console.warn("Matugen exited with status", exitCode)
        }
    }

    Timer {
        id: saveTimer
        interval: 500
        onTriggered: root.saveColors()
    }

    Component.onCompleted: {
        loadColors()
        loadLayout()
        loadExtraSettings()
        // The palette file already matches the wallpaper loaded at startup (written by
        // random_wallpaper.sh), so apply it directly instead of regenerating from a
        // possibly stale saved wallpaperPath.
        if (materialPalette === "Matugen")
            loadMatugenPalette()
    }

    onSelectedColorChanged: {
        syncPicker()
        if (settingsLoaded)
            setTargetColor(selectedTarget, selectedColor)
    }
    onSelectedTargetChanged: selectedColor = colorForTarget(selectedTarget)

    // Font
    property string fontFamily: "JetBrainsMono Nerd Font"
    property int fontSize: 14

    // System info properties
    property string kernelVersion: "Linux"
    property int cpuUsage: 0
    property int memUsage: 0
    property int diskUsage: 0
    property int volumeLevel: 0
    property string activeWindow: "Window"
    property string currentLayout: "Tile"

    // CPU tracking
    property var lastCpuIdle: 0
    property var lastCpuTotal: 0

    // Kernel version
    Process {
        id: kernelProc
        command: ["uname", "-r"]
        stdout: SplitParser {
            onRead: data => {
                if (data) kernelVersion = data.trim()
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

                if (lastCpuTotal > 0) {
                    var totalDiff = total - lastCpuTotal
                    var idleDiff = idleTime - lastCpuIdle
                    if (totalDiff > 0) {
                        cpuUsage = Math.round(100 * (totalDiff - idleDiff) / totalDiff)
                    }
                }
                lastCpuTotal = total
                lastCpuIdle = idleTime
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
                memUsage = Math.round(100 * used / total)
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
                diskUsage = parseInt(percentStr.replace('%', '')) || 0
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
                    volumeLevel = Math.round(parseFloat(match[1]) * 100)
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
                activeWindow = info.title
                // fullscreen: 0 none, 1 maximised, 2 fullscreen, 3 both
                if (info.fullscreen >= 2) currentLayout = "Fullscreen"
                else if (info.fullscreen === 1) currentLayout = "Maximised"
                else if (info.floating) currentLayout = "Floating"
                else currentLayout = "Tiled"
            }
        }
        Component.onCompleted: running = true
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

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar
            property var modelData
            screen: modelData

            property bool vertical: root.barPosition === "Left" || root.barPosition === "Right"

            anchors {
                top: root.barPosition === "Top" || vertical
                bottom: root.barPosition === "Bottom"
                left: root.barPosition === "Left" || !vertical
                right: root.barPosition === "Right" || !vertical
            }

            implicitWidth: vertical ? 30 : 0
            implicitHeight: vertical ? 0 : 30
            color: root.barBackground

            margins {
                top: 0
                bottom: 0
                left: 0
                right: 0
            }

            Rectangle {
                anchors.fill: parent
                color: root.barBackground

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

                        Image {
                            anchors.fill: parent
                            source: Qt.resolvedUrl("icons/tonybtw.png")
                            fillMode: Image.PreserveAspectFit
                        }
                    }

                    Item { Layout.preferredWidth: 8 }

                    Rectangle {
                        Layout.preferredWidth: 25
                        Layout.preferredHeight: 24
                        radius: 4
                        color: colorButtonArea.containsMouse ? Qt.darker(root.barBackground, 1.25) : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰏘"
                            color: root.colFg
                            font.pixelSize: 17
                            font.family: root.fontFamily
                        }
                        MouseArea {
                            id: colorButtonArea
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                var sameScreen = root.editorScreen === bar.modelData
                                root.editorScreen = bar.modelData
                                root.colorEditorVisible = !(root.colorEditorVisible && sameScreen)
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 25
                        Layout.preferredHeight: 24
                        radius: 4
                        color: settingsButtonArea.containsMouse ? Qt.darker(root.barBackground, 1.25) : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰒓"
                            color: root.colFg
                            font.pixelSize: 16
                            font.family: root.fontFamily
                        }
                        MouseArea {
                            id: settingsButtonArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.settingsVisible = !root.settingsVisible
                        }
                    }

                    Repeater {
                        model: 9

                        Rectangle {
                            Layout.preferredWidth: 20
                            Layout.preferredHeight: parent.height
                            color: "transparent"

                            property var workspace: Hyprland.workspaces.values.find(ws => ws.id === index + 1) ?? null
                            property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
                            property bool hasWindows: workspace !== null

                            Text {
                                text: index + 1
                                color: parent.isActive ? root.workspaceActive : (parent.hasWindows ? root.workspaceOccupied : root.workspaceEmpty)
                                font.pixelSize: root.fontSize
                                font.family: root.fontFamily
                                font.bold: true
                                anchors.centerIn: parent
                            }

                            Rectangle {
                                width: 20
                                height: 3
                                color: parent.isActive ? root.workspaceIndicatorActive : root.workspaceIndicatorInactive
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: Hyprland.dispatch(
                                    Hyprland.usingLua
                                        ? "hl.dsp.focus({workspace = " + (index + 1) + "})"
                                        : "workspace " + (index + 1)
                                )
                            }
                        }
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 8
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Text {
                        text: currentLayout
                        color: root.layoutTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.leftMargin: 5
                        Layout.rightMargin: 5
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 2
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Text {
                        text: activeWindow
                        color: root.activeWindowTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.fillWidth: true
                        Layout.leftMargin: 8
                        elide: Text.ElideRight
                        maximumLineCount: 1
                    }

                    Text {
                        text: kernelVersion
                        color: root.kernelTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.rightMargin: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 0
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Text {
                        text: "CPU: " + cpuUsage + "%"
                        color: root.cpuTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.rightMargin: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 0
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Text {
                        text: "Mem: " + memUsage + "%"
                        color: root.memoryTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.rightMargin: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 0
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Text {
                        text: "Disk: " + diskUsage + "%"
                        color: root.diskTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.rightMargin: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 0
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Text {
                        text: "Vol: " + volumeLevel + "%"
                        color: root.volumeTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.rightMargin: 8
                    }

                    Rectangle {
                        Layout.preferredWidth: 1
                        Layout.preferredHeight: 16
                        Layout.alignment: Qt.AlignVCenter
                        Layout.leftMargin: 0
                        Layout.rightMargin: 8
                        color: root.separatorColor
                    }

                    Rectangle {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 22
                        radius: 4
                        color: spotifyArea.containsMouse ? "#263449" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰓇"
                            color: root.spotifyPlaying ? "#8bd2a8" : root.colFg
                            font.pixelSize: 16
                            font.family: root.fontFamily
                        }
                        MouseArea {
                            id: spotifyArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                spotifyToggleProc.running = true
                                spotifyMetadataProc.running = true
                                spotifyStatusProc.running = true
                            }
                        }
                        ToolTip.visible: spotifyArea.containsMouse
                        ToolTip.text: root.spotifyTrack + "   click to play/pause"
                        ToolTip.delay: 500
                    }

                    Rectangle {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 22
                        radius: 4
                        color: bluetoothArea.containsMouse ? "#263449" : "transparent"
                        Text {
                            anchors.centerIn: parent
                            text: "󰂯"
                            color: root.bluetoothPowered ? "#8bd2ff" : "#778398"
                            font.pixelSize: 16
                            font.family: root.fontFamily
                        }
                        MouseArea {
                            id: bluetoothArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                bluetoothToggleProc.running = true
                                bluetoothInfoProc.running = true
                            }
                        }
                        ToolTip.visible: bluetoothArea.containsMouse
                        ToolTip.text: root.bluetoothStatus + "   click to toggle"
                        ToolTip.delay: 500
                    }

                    Text {
                        id: clockText
                        text: Qt.formatDateTime(new Date(), "ddd, MMM dd - HH:mm:ss")
                        color: root.clockTextColor
                        font.pixelSize: root.fontSize
                        font.family: root.fontFamily
                        font.bold: true
                        Layout.rightMargin: 8

                        Timer {
                            interval: 1000
                            running: true
                            repeat: true
                            onTriggered: clockText.text = Qt.formatDateTime(new Date(), "ddd, MMM dd - HH:mm:ss")
                        }
                    }

                    Item { Layout.preferredWidth: 8 }
                }
            }


        }
    }

    // Main settings window, opened from the gear icon in the bar.
    PanelWindow {
        id: settingsWindow
        visible: root.settingsVisible
        screen: Quickshell.screens[0]
        anchors { top: true; left: true }
        margins { top: 38; left: 48 }
        implicitWidth: 1040
        implicitHeight: 660
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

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

                // Navigation sidebar
                Rectangle {
                    Layout.preferredWidth: 176
                    Layout.fillHeight: true
                    color: "#090c12"
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 5

                        Text {
                            text: "  Settings"
                            color: "#e6edf7"
                            font.family: root.fontFamily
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
                                    font.family: root.fontFamily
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
                                        color: root.settingsPage === modelData ? "#243449" : navArea.containsMouse ? "#171e2a" : "transparent"
                                        Text {
                                            anchors.left: parent.left
                                            anchors.leftMargin: 9
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: root.moduleIcon(parent.modelData) + "   " + parent.modelData
                                            color: root.settingsPage === parent.modelData ? "#8bd2ff" : "#b6c0d0"
                                            font.family: root.fontFamily
                                            font.pixelSize: 10
                                        }
                                        MouseArea {
                                            id: navArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: root.settingsPage = parent.modelData
                                        }
                                    }
                                }
                            }
                        }
                        Item { Layout.fillHeight: true }
                        Text { text: "Quickshell settings"; color: "#566174"; font.pixelSize: 9; font.family: root.fontFamily }
                    }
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
                                text: root.settingsPage
                                color: "#e4ebf5"
                                font.family: root.fontFamily
                                font.pixelSize: 15
                                font.bold: true
                            }
                            Item { Layout.fillWidth: true }
                            Rectangle {
                                width: 25; height: 25; radius: 4
                                color: closeArea.containsMouse ? "#343d4d" : "transparent"
                                Text { anchors.centerIn: parent; text: "×"; color: "#c6d0df"; font.pixelSize: 18 }
                                MouseArea { id: closeArea; anchors.fill: parent; hoverEnabled: true; onClicked: root.settingsVisible = false }
                            }
                        }

                        // Bar Settings page
                        ColumnLayout {
                            visible: root.settingsPage === "Bar Settings"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 14

                            Text { text: "Position"; color: "#9daabd"; font.family: root.fontFamily; font.pixelSize: 10 }
                            RowLayout {
                                spacing: 7
                                Repeater {
                                    model: ["Top", "Bottom", "Left", "Right"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        Layout.preferredWidth: 66
                                        Layout.preferredHeight: 27
                                        radius: 5
                                        color: root.barPosition === modelData ? "#245a7b" : "#202735"
                                        border.color: root.barPosition === modelData ? "#63c4f5" : "#303a4b"
                                        Text { anchors.centerIn: parent; text: parent.modelData; color: "#d7e3f1"; font.family: root.fontFamily; font.pixelSize: 10 }
                                        MouseArea { anchors.fill: parent; onClicked: root.setBarPosition(parent.modelData) }
                                    }
                                }
                            }

                            Text { text: "Drag and drop modules to reorder or change their position"; color: "#9daabd"; font.family: root.fontFamily; font.pixelSize: 10; Layout.topMargin: 5 }

                            GridLayout {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                columns: 6
                                columnSpacing: 9
                                rowSpacing: 8

                                Repeater {
                                    model: [
                                        { key: "left", title: "  Left" },
                                        { key: "center", title: "  Center" },
                                        { key: "right", title: "  Right" },
                                        { key: "inactive", title: "  Inactive" },
                                        { key: "dockL", title: "  Dock L" },
                                        { key: "dockR", title: "  Dock R" }
                                    ]
                                    delegate: Rectangle {
                                        required property var modelData
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.minimumWidth: 115
                                        radius: 5
                                        color: "#151b26"
                                        border.color: "#293344"

                                        property string groupKey: modelData.key
                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 6
                                            spacing: 6
                                            Text {
                                                text: modelData.title
                                                color: "#b8c7d9"
                                                font.family: root.fontFamily
                                                font.pixelSize: 10
                                                font.bold: true
                                                Layout.alignment: Qt.AlignHCenter
                                            }
                                            Rectangle { Layout.fillWidth: true; height: 1; color: "#293344" }
                                            DropArea {
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true
                                                onDropped: drop => {
                                                    if (drop.source && drop.source.moduleName)
                                                        root.moveModule(drop.source.moduleName, groupKey)
                                                }
                                                ColumnLayout {
                                                    anchors.fill: parent
                                                    spacing: 5
                                                    Repeater {
                                                        model: root.moduleGroups[groupKey] || []
                                                        delegate: Rectangle {
                                                            id: moduleCard
                                                            required property string modelData
                                                            property string moduleName: modelData
                                                            Layout.fillWidth: true
                                                            Layout.preferredHeight: 29
                                                            radius: 4
                                                            color: moduleDrag.active ? "#34516b" : "#252d3b"
                                                            border.color: "#354256"
                                                            opacity: moduleDrag.active ? 0.7 : 1
                                                            Drag.active: moduleDrag.active
                                                            Drag.source: moduleCard
                                                            Drag.dragType: Drag.Automatic
                                                            Drag.supportedActions: Qt.MoveAction
                                                            Drag.hotSpot.x: width / 2
                                                            Drag.hotSpot.y: height / 2
                                                            Text { anchors.centerIn: parent; text: root.moduleIcon(parent.moduleName) + "  " + parent.moduleName; color: "#d3dce9"; font.family: root.fontFamily; font.pixelSize: 9 }
                                                            DragHandler { id: moduleDrag; target: null }
                                                        }
                                                    }
                                                    Item { Layout.fillHeight: true }
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Item { Layout.fillWidth: true }
                                Button {
                                    text: "Save"
                                    onClicked: { root.saveLayout(); root.settingsVisible = false }
                                    contentItem: Text { text: parent.text; color: "#07131c"; font.family: root.fontFamily; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                                    background: Rectangle { radius: 5; color: "#77c9f2" }
                                }
                            }
                        }

                        // Dock configuration
                        ColumnLayout {
                            visible: root.settingsPage === "Dock Settings"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 13
                            Text { text: "Dock behaviour and appearance"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 11 }
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Enable dock"; color: "#d7e3f1"; font.family: root.fontFamily; Layout.fillWidth: true }
                                Switch { checked: root.dockEnabled; onToggled: { root.dockEnabled = checked; root.saveExtraSettings() } }
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Text { text: "Auto-hide"; color: "#d7e3f1"; font.family: root.fontFamily; Layout.fillWidth: true }
                                Switch { checked: root.dockAutoHide; onToggled: { root.dockAutoHide = checked; root.saveExtraSettings() } }
                            }
                            Text { text: "Indicator style"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            ComboBox {
                                Layout.fillWidth: true
                                model: ["Pill", "Dot", "Line", "None"]
                                currentIndex: model.indexOf(root.dockIndicatorStyle)
                                onActivated: { root.dockIndicatorStyle = currentText; root.saveExtraSettings() }
                            }
                            Text { text: "Icon scale: " + Math.round(root.dockIconScale * 100) + "%"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            Slider {
                                Layout.fillWidth: true; from: 0.65; to: 1.6; value: root.dockIconScale
                                onMoved: { root.dockIconScale = value; root.saveExtraSettings() }
                            }
                            Text { text: "Spacing: " + root.dockSpacing + " px"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            Slider {
                                Layout.fillWidth: true; from: 2; to: 24; stepSize: 1; value: root.dockSpacing
                                onMoved: { root.dockSpacing = Math.round(value); root.saveExtraSettings() }
                            }
                            Text { text: "Alignment"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            ComboBox {
                                Layout.fillWidth: true
                                model: ["Left", "Center", "Right"]
                                currentIndex: model.indexOf(root.dockAlignment)
                                onActivated: { root.dockAlignment = currentText; root.saveExtraSettings() }
                            }
                            Text { text: "The dock preview appears at the bottom of the screen. Auto-hide is saved as a preference; hover-triggered hiding is not yet wired."; color: "#778398"; font.family: root.fontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }

                        // Material You palette settings
                        ColumnLayout {
                            visible: root.settingsPage === "Material You"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 12
                            Text { text: "Wallpaper-derived colour palette"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 11 }
                            Text { text: "Choose a palette preset, or run matugen against a wallpaper. Preset palettes apply directly to the bar."; color: "#778398"; font.family: root.fontFamily; font.pixelSize: 10; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                            Text { text: "Appearance mode"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            ComboBox {
                                Layout.fillWidth: true; model: ["Dark", "Light"]
                                currentIndex: model.indexOf(root.materialMode)
                                onActivated: { root.materialMode = currentText; root.applyMaterialPalette(root.materialPalette) }
                            }
                            Text { text: "Colour scheme"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            ComboBox {
                                Layout.fillWidth: true
                                model: ["Tonal Spot", "Vibrant", "Expressive", "Fruit Salad", "Rainbow", "Monochrome"]
                                currentIndex: model.indexOf(root.materialScheme)
                                onActivated: { root.materialScheme = currentText; root.saveExtraSettings() }
                            }
                            Text { text: "Preset palette"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            RowLayout {
                                Layout.fillWidth: true
                                Repeater {
                                    model: ["Blue", "Purple", "Green", "Orange"]
                                    delegate: Rectangle {
                                        required property string modelData
                                        Layout.fillWidth: true; Layout.preferredHeight: 44; radius: 5
                                        color: root.materialPalettes[modelData][3]
                                        border.width: root.materialPalette === modelData ? 2 : 1
                                        border.color: root.materialPalette === modelData ? "#ffffff" : "#3b4657"
                                        Text { anchors.centerIn: parent; text: parent.modelData; color: "white"; font.family: root.fontFamily; font.pixelSize: 9 }
                                        MouseArea { anchors.fill: parent; onClicked: root.applyMaterialPalette(parent.modelData) }
                                    }
                                }
                            }
                            TextField {
                                Layout.fillWidth: true
                                text: root.wallpaperPath
                                placeholderText: "/path/to/wallpaper.png"
                                onTextEdited: root.wallpaperPath = text
                            }
                            RowLayout {
                                Layout.fillWidth: true
                                Button {
                                    text: "Generate from wallpaper"
                                    enabled: root.wallpaperPath.length > 0
                                    onClicked: { root.saveExtraSettings(); root.generateMatugenPalette() }
                                }
                                Item { Layout.fillWidth: true }
                                Button { text: "Save"; onClicked: root.saveExtraSettings() }
                            }
                            Text { text: "Install matugen and use the included template. Wallpaper palettes are applied to the bar automatically; changing a wallpaper through the supplied script regenerates the theme."; color: "#778398"; font.family: root.fontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }

                        // Bluetooth controls
                        ColumnLayout {
                            visible: root.settingsPage === "Bluetooth"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 12
                            Text { text: root.bluetoothStatus; color: "#d7e3f1"; font.family: root.fontFamily; font.pixelSize: 12 }
                            RowLayout {
                                Text { text: "Bluetooth power"; color: "#aab8ca"; font.family: root.fontFamily; Layout.fillWidth: true }
                                Switch { checked: root.bluetoothPowered; onToggled: { bluetoothToggleProc.running = true; bluetoothInfoProc.running = true } }
                            }
                            Button { text: "Refresh status"; onClicked: bluetoothInfoProc.running = true }
                            Text { text: "Uses bluetoothctl. Pairing and device management can be added once the basic module is working."; color: "#778398"; font.family: root.fontFamily; font.pixelSize: 9; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                        }

                        // Spotify controls
                        ColumnLayout {
                            visible: root.settingsPage === "Spotify"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 12
                            Text { text: root.spotifyTrack; color: "#d7e3f1"; font.family: root.fontFamily; font.pixelSize: 12 }
                            Text { text: root.spotifyPlaying ? "Playing" : "Paused / stopped"; color: "#aab8ca"; font.family: root.fontFamily; font.pixelSize: 10 }
                            RowLayout {
                                Button { text: "Play / Pause"; onClicked: { spotifyToggleProc.running = true; spotifyStatusProc.running = true } }
                                Button { text: "Refresh"; onClicked: { spotifyMetadataProc.running = true; spotifyStatusProc.running = true } }
                            }
                            Text { text: "Requires Spotify and playerctl (MPRIS) to be available."; color: "#778398"; font.family: root.fontFamily; font.pixelSize: 9 }
                        }

                        // Remaining pages are placeholders until their individual modules are implemented.
                        ColumnLayout {
                            visible: root.settingsPage !== "Bar Settings"
                                && root.settingsPage !== "Dock Settings"
                                && root.settingsPage !== "Material You"
                                && root.settingsPage !== "Bluetooth"
                                && root.settingsPage !== "Spotify"
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Text {
                                text: root.settingsPage + " settings will be added here."
                                color: "#9daabd"
                                font.family: root.fontFamily
                                font.pixelSize: 11
                            }
                        }
                    }
                }
            }
        }
    }

    // Bottom dock. In auto-hide mode a slim reveal strip remains available.
    PanelWindow {
        id: dockWindow
        visible: root.dockEnabled
        screen: Quickshell.screens[0]
        anchors { bottom: true; left: true; right: true }
        margins { bottom: 6 }
        implicitHeight: root.dockAutoHide && !dockHover.containsMouse ? 8 : 72
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            width: Math.min(parent.width - 24, 590)
            height: parent.height
            radius: 13
            color: "#d9161b26"
            border.color: "#554b5a70"
            opacity: dockHover.containsMouse ? 1.0 : (root.dockAutoHide ? 0.22 : 0.96)

            MouseArea {
                id: dockHover
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.NoButton
            }

            RowLayout {
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: root.dockAlignment === "Center" ? parent.horizontalCenter : undefined
                anchors.left: root.dockAlignment === "Left" ? parent.left : undefined
                anchors.right: root.dockAlignment === "Right" ? parent.right : undefined
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: root.dockSpacing
                Repeater {
                    // Bottom-dock launchers mirror the applications and
                    // commands in hypr_modules/keybindings.conf.
                    model: [
                        { label: "Rofi · Super+R", glyph: "󰀻", command: "~/.config/rofi/launchers/type-2/launcher.sh" },
                        { label: "Terminal · Super+S", glyph: "󰆍", command: "kitty" },
                        { label: "Emacs · Super+E", glyph: "󰘦", command: "emacs --init-directory ~/.config/emacs" },
                        { label: "Brave · Super+B", glyph: "󰖟", command: "brave | firefox" },
                        { label: "Blender · Super+Shift+B", glyph: "󰂫", command: "blender" },
                        { label: "VS Code · Super+V", glyph: "󰨞", command: "code-insiders" },
                        { label: "Files · Super+F", glyph: "󰉋", command: "nautilus" },
                        { label: "KiCad · Super+K", glyph: "󰛨", command: "kicad" },
                        { label: "Digital · Super+D", glyph: "󰍹", command: "~/Downloads/Digital/Digital.sh" },
                        { label: "Waypaper · Super+W", glyph: "󰸉", command: "waypaper" },
                        { label: "Spotify", glyph: "󰓇", command: "spotify" }
                    ]
                    delegate: Rectangle {
                        required property var modelData
                        Layout.preferredWidth: 38 * root.dockIconScale
                        Layout.preferredHeight: 38 * root.dockIconScale
                        radius: 9
                        color: dockIconArea.containsMouse ? "#40536b" : "#263244"
                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData.glyph
                            color: "#e4edf8"
                            font.pixelSize: 20 * root.dockIconScale
                        }
                        MouseArea {
                            id: dockIconArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: dockLaunch.command = ["sh", "-c", parent.modelData.command], dockLaunch.running = true
                        }
                        ToolTip.visible: dockIconArea.containsMouse
                        ToolTip.text: modelData.label
                    }
                }
            }
        }
    }

    Process {
        id: dockLaunch
        command: ["sh", "-c", "true"]
    }

    PanelWindow {
        id: colorEditor
        visible: root.colorEditorVisible
        screen: root.editorScreen ?? Quickshell.screens[0]
        anchors {
            top: true
            left: true
        }
        margins {
            top: 36
            left: 8
        }
        implicitWidth: 390
        implicitHeight: 495
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.OnDemand

        Rectangle {
            anchors.fill: parent
            color: "#202332"
            radius: 10
            border.color: "#454b63"
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 10

                    Text {
                        text: "BAR COLOUR CUSTOMISER"
                        color: "#edf6fd"
                        font.family: root.fontFamily
                        font.pixelSize: 14
                        font.bold: true
                    }

                    ComboBox {
                        id: targetSelector
                        Layout.fillWidth: true
                        model: [
                            "Background", "Active workspace text",
                            "Occupied workspace text", "Empty workspace text",
                            "Active workspace underline", "Inactive workspace underline",
                            "Layout text", "Active window title", "Kernel text",
                            "CPU text", "Memory text", "Disk text", "Volume text",
                            "Clock text", "Separators"
                        ]
                        currentIndex: model.indexOf(root.selectedTarget)
                        onActivated: root.selectedTarget = currentText
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Item {
                            id: colourWheelArea
                            Layout.preferredWidth: 220
                            Layout.preferredHeight: 220
                            Layout.minimumWidth: 220
                            Layout.minimumHeight: 220

                            Canvas {
                                id: colourWheel
                                anchors.fill: parent
                                renderStrategy: Canvas.Immediate
                                onWidthChanged: requestPaint()
                                onHeightChanged: requestPaint()

                                onPaint: {
                                    var ctx = getContext("2d")
                                    if (!ctx || width <= 0 || height <= 0)
                                        return

                                    var pixels = ctx.createImageData(width, height)
                                    var cx = width / 2
                                    var cy = height / 2
                                    var radius = Math.min(width, height) / 2 - 2

                                    for (var py = 0; py < height; py++) {
                                        for (var px = 0; px < width; px++) {
                                            var dx = px - cx
                                            var dy = py - cy
                                            var distance = Math.sqrt(dx * dx + dy * dy)
                                            var i = (py * width + px) * 4

                                            if (distance <= radius) {
                                                var hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360
                                                var rgb = Qt.hsva(hue / 360, distance / radius, 1, 1)
                                                pixels.data[i] = Math.round(rgb.r * 255)
                                                pixels.data[i + 1] = Math.round(rgb.g * 255)
                                                pixels.data[i + 2] = Math.round(rgb.b * 255)
                                                pixels.data[i + 3] = 255
                                            } else {
                                                pixels.data[i] = 0
                                                pixels.data[i + 1] = 0
                                                pixels.data[i + 2] = 0
                                                pixels.data[i + 3] = 0
                                            }
                                        }
                                    }
                                    ctx.putImageData(pixels, 0, 0)
                                }

                                Component.onCompleted: requestPaint()
                            }

                            MouseArea {
                                id: colourWheelMouse
                                anchors.fill: parent
                                z: 2
                                acceptedButtons: Qt.LeftButton
                                hoverEnabled: true

                                function chooseColour(px, py) {
                                    var cx = width / 2
                                    var cy = height / 2
                                    var radius = Math.min(width, height) / 2 - 2
                                    var dx = px - cx
                                    var dy = py - cy
                                    var distance = Math.min(Math.sqrt(dx * dx + dy * dy), radius)
                                    var hue = (Math.atan2(dy, dx) * 180 / Math.PI + 360) % 360
                                    root.editHue = (hue % 360) / 360
                                    root.editSat = distance / radius
                                    root.selectedColor = Qt.hsva(root.editHue, root.editSat, 1, 1) // the colour shown on the wheel
                                }

                                onPressed: mouse => chooseColour(mouse.x, mouse.y)
                                onPositionChanged: mouse => { if (pressed) chooseColour(mouse.x, mouse.y) }
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 58
                                radius: 6
                                color: root.selectedColor
                                border.color: "#ffffff"

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: pickerPopup.open()
                                }

                                Popup {
                                    id: pickerPopup
                                    x: parent.width - width
                                    y: parent.height + 4
                                    padding: 8
                                    background: Rectangle {
                                        color: "#191b1c"
                                        radius: 6
                                        border.color: "#454b63"
                                    }

                                    Column {
                                        spacing: 8

                                        function apply(h, sat, val, alpha) {
                                            root.editHue = h
                                            root.editSat = sat
                                            root.selectedColor = Qt.hsva(h, sat, val, alpha)
                                        }
                                        id: picker

                                        // Saturation (left to right) and brightness (bottom to top)
                                        Rectangle {
                                            width: 206
                                            height: 150
                                            color: Qt.hsva(root.editHue, 1, 1, 1)

                                            Rectangle {
                                                anchors.fill: parent
                                                gradient: Gradient {
                                                    orientation: Gradient.Horizontal
                                                    GradientStop { position: 0; color: "#ffffffff" }
                                                    GradientStop { position: 1; color: "#00ffffff" }
                                                }
                                            }
                                            Rectangle {
                                                anchors.fill: parent
                                                gradient: Gradient {
                                                    GradientStop { position: 0; color: "#00000000" }
                                                    GradientStop { position: 1; color: "#ff000000" }
                                                }
                                            }
                                            Rectangle {
                                                width: 10
                                                height: 10
                                                radius: 5
                                                x: root.editSat * parent.width - 5
                                                y: (1 - root.selectedColor.hsvValue) * parent.height - 5
                                                color: "transparent"
                                                border.width: 2
                                                border.color: root.selectedColor.hsvValue > 0.6 ? "black" : "white"
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                function choose(mouse) {
                                                    var sat = Math.max(0, Math.min(1, mouse.x / width))
                                                    var val = 1 - Math.max(0, Math.min(1, mouse.y / height))
                                                    picker.apply(root.editHue, sat, val, root.selectedColor.a)
                                                }
                                                onPressed: mouse => choose(mouse)
                                                onPositionChanged: mouse => choose(mouse)
                                            }
                                        }

                                        // Hue
                                        Rectangle {
                                            width: 206
                                            height: 16
                                            gradient: Gradient {
                                                orientation: Gradient.Horizontal
                                                GradientStop { position: 0.000; color: "#ff0000" }
                                                GradientStop { position: 0.167; color: "#ffff00" }
                                                GradientStop { position: 0.333; color: "#00ff00" }
                                                GradientStop { position: 0.500; color: "#00ffff" }
                                                GradientStop { position: 0.667; color: "#0000ff" }
                                                GradientStop { position: 0.833; color: "#ff00ff" }
                                                GradientStop { position: 1.000; color: "#ff0000" }
                                            }
                                            Rectangle {
                                                width: 4
                                                height: parent.height
                                                x: root.editHue * parent.width - 2
                                                color: "white"
                                                border.color: "black"
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                function choose(mouse) {
                                                    var h = Math.max(0, Math.min(0.999, mouse.x / width))
                                                    picker.apply(h, root.editSat, root.selectedColor.hsvValue, root.selectedColor.a)
                                                }
                                                onPressed: mouse => choose(mouse)
                                                onPositionChanged: mouse => choose(mouse)
                                            }
                                        }

                                        // Opacity
                                        Rectangle {
                                            width: 206
                                            height: 16
                                            gradient: Gradient {
                                                orientation: Gradient.Horizontal
                                                GradientStop { position: 0; color: Qt.rgba(root.selectedColor.r, root.selectedColor.g, root.selectedColor.b, 0) }
                                                GradientStop { position: 1; color: Qt.rgba(root.selectedColor.r, root.selectedColor.g, root.selectedColor.b, 1) }
                                            }
                                            border.color: "#454b63"
                                            Rectangle {
                                                width: 4
                                                height: parent.height
                                                x: root.selectedColor.a * parent.width - 2
                                                color: "white"
                                                border.color: "black"
                                            }
                                            MouseArea {
                                                anchors.fill: parent
                                                function choose(mouse) {
                                                    var alpha = Math.max(0, Math.min(1, mouse.x / width))
                                                    picker.apply(root.editHue, root.editSat, root.selectedColor.hsvValue, alpha)
                                                }
                                                onPressed: mouse => choose(mouse)
                                                onPositionChanged: mouse => choose(mouse)
                                            }
                                        }

                                    Grid {
                                        columns: 7
                                        spacing: 4

                                        Repeater {
                                            model: [
                                                root.blueA, root.blueB, root.blueC, root.blueD, root.blueE, root.blueF, root.blueG,
                                                root.brownA, root.brownB, root.brownC, root.brownD, root.brownE, root.brownF, root.brownG,
                                                root.greyA, root.greyB, root.greyC, root.greyD, root.greyE, root.greyF, root.greyG,
                                                root.colBg, root.colFg, root.colCyan, root.colPurple, root.colRed, root.colYellow, root.colBlue
                                            ]

                                            Rectangle {
                                                required property color modelData
                                                width: 26
                                                height: 22
                                                radius: 4
                                                color: modelData
                                                border.color: "#454b63"

                                                MouseArea {
                                                    anchors.fill: parent
                                                    onClicked: {
                                                        root.selectedColor = parent.modelData
                                                    }
                                                }
                                            }
                                        }
                                    }
                                    }
                                }
                            }

                            Text {
                                text: "Click box for picker"
                                color: "#c2c9cc"
                                font.family: root.fontFamily
                                font.pixelSize: 11
                            }

                            TextField {
                                id: hexField
                                Layout.fillWidth: true
                                text: root.selectedColor.toString()
                                placeholderText: "#RRGGBB or #AARRGGBB"
                                color: "#edf6fd"
                                background: Rectangle {
                                    color: "#191b1c"
                                    radius: 4
                                    border.color: hexField.activeFocus ? "#58aff0" : "#454b63"
                                }
                                onAccepted: {
                                    var candidate = text.trim()
                                    if (/^#[0-9a-fA-F]{6}$/.test(candidate) ||
                                        /^#[0-9a-fA-F]{8}$/.test(candidate))
                                        root.selectedColor = candidate
                                    text = Qt.binding(() => root.selectedColor.toString())
                                }
                            }

                            Button {
                                text: "Reset element"
                                Layout.fillWidth: true
                                onClicked: root.selectedColor = root.defaultColors[root.selectedTarget]
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: "Brightness"
                            color: "#c2c9cc"
                            font.family: root.fontFamily
                            font.pixelSize: 11
                        }

                        Slider {
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            value: root.selectedColor.hsvValue
                            onMoved: root.selectedColor = Qt.hsva(root.editHue, root.editSat, value, root.selectedColor.a)
                        }
                    }

                    Text {
                        text: "Select an element, then click or drag on the wheel. Changes apply immediately."
                        color: "#9ba3a8"
                        font.family: root.fontFamily
                        font.pixelSize: 10
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
            }
        }

        onVisibleChanged: {
            if (visible) {
                root.selectedTarget = targetSelector.currentText
                root.selectedColor = root.colorForTarget(root.selectedTarget)
                root.syncPicker()
            }
        }
    }
}

