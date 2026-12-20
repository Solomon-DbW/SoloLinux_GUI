import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Spotify controls.
ColumnLayout {
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 12

    Text { text: SystemStats.spotifyTrack; color: "#d7e3f1"; font.family: Theme.fontFamily; font.pixelSize: 12 }
    Text { text: SystemStats.spotifyPlaying ? "Playing" : "Paused / stopped"; color: "#aab8ca"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    RowLayout {
        Button { text: "Play / Pause"; onClicked: SystemStats.toggleSpotify() }
        Button { text: "Refresh"; onClicked: SystemStats.refreshSpotify() }
    }
    Text { text: "Requires Spotify and playerctl (MPRIS) to be available."; color: "#778398"; font.family: Theme.fontFamily; font.pixelSize: 9 }
}
