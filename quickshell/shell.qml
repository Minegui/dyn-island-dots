import "./overlay"
import "../theme"
import Quickshell
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    property bool isBarHidden: false

    PanelWindow {
        id: mainWindow

        anchors {top: true; left: true; right: true}

        implicitHeight: Screen.height
        WlrLayershell.exclusiveZone: isBarHidden ? 0: 36
        WlrLayershell.layer: island.isExpanded ? WlrLayer.Top : WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        color: "transparent"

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
        
        DynamicIsland {
            id: island

            visible: !isBarHidden

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10
        }
    }
}
