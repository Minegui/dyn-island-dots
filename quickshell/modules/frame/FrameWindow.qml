import Quickshell
import Quickshell.Wayland
import QtQuick

// Full-screen, click-through layer that draws the rounded screen corners and
// reserves the strip at the top for the island.
PanelWindow {
    id: window

    property bool barHidden: false

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: screen.height
    exclusiveZone: barHidden ? 0 : 36
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    color: "transparent"

    mask: Region {}

    Rectangle {
        id: frame

        property int frameThickness: 0

        anchors.fill: parent
        anchors.margins: frameThickness - border.width
        color: "transparent"
        radius: 40 + frameThickness
        antialiasing: true
        border {
            color: "black"
            width: radius / 2
            pixelAligned: false
        }
    }
}
