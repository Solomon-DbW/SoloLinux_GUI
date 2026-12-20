import QtQuick
import QtQuick.Layouts
import qs.services

BarText {
    id: clockText
    text: Qt.formatDateTime(new Date(), "ddd, MMM dd - HH:mm:ss")
    color: Theme.clockTextColor

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: clockText.text = Qt.formatDateTime(new Date(), "ddd, MMM dd - HH:mm:ss")
    }
}
