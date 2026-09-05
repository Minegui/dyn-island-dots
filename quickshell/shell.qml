import Quickshell
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    property bool isBarHidden: true

    PanelWindow {
        id: mainWindow

        anchors {top: true; left: true; right: true}

        implicitHeight: Screen.height
        WlrLayershell.exclusiveZone: isBarHidden ? 0: 30
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        color: "transparent"

        Rectangle {
            id: frame

            property int frameWidth: 0

            anchors.fill: parent
            anchors.margins: frameWidth - border.width
            color: "transparent"
            radius: 40 + frameWidth
            antialiasing: true
            border {
                color: '#000000'
                width: radius / 2
                pixelAligned: false
            }
        }
    }
}