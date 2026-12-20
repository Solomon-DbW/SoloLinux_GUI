pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Colours, palettes, the colour-editor state and Matugen / Material You theming.
Singleton {
    id: root

    // Touching any Theme property instantiates the singleton; this makes that explicit.
    function init() {}

    // Font
    property string fontFamily: "JetBrainsMono Nerd Font"
    property int fontSize: 14

    // Base theme colours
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

    // Colour editor state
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

    // Material You settings (persisted by Config.saveExtraSettings)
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
        Config.saveExtraSettings()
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

            // The original had identical Dark/Light branches here, so they are merged.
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

    onSelectedColorChanged: {
        syncPicker()
        if (settingsLoaded)
            setTargetColor(selectedTarget, selectedColor)
    }
    onSelectedTargetChanged: selectedColor = colorForTarget(selectedTarget)

    FileView {
        id: settingsFile
        path: Quickshell.statePath("bar-colours.json")
        blockLoading: true
        printErrors: false // the file does not exist on first run
        onSaveFailed: error => console.warn("Could not save colours:", error)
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
        // Skip the initial load; Config applies it after settings are read.
        onLoaded: if (root.settingsLoaded) root.loadMatugenPalette()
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

    Component.onCompleted: loadColors()
}
