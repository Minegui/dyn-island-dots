import "./overlay"
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Effects

ShellRoot {
    id: root

    property bool isBarHidden: false

    PanelWindow {
        id: mainWindow

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: screen.height
        exclusiveZone: root.isBarHidden ? 0 : 36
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

    PanelWindow {
        id: islandWindow

        screen: mainWindow.screen
        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: Math.ceil(island.height + island.anchors.topMargin)
        visible: !root.isBarHidden

        WlrLayershell.layer: island.state !== "volume" ? WlrLayer.Top : WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        mask: Region {
            item: islandWindow.visible && island.state !== "volume" ? island : null
            radius: island.radius
        }

        DynamicIsland {
            id: island

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10
        }
    }
}
