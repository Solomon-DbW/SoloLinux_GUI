pragma Singleton

import Quickshell
import QtQuick

// Nerd Font symbols used by the settings navigation and module cards.
Singleton {
    function forName(name) {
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
}
