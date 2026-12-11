import qs.modules.frame
import qs.services
import Quickshell
import Quickshell.Wayland
import QtQuick
import QtQuick.Shapes

PanelWindow {
    id: window

    property int frameThickness: 0
    property int cornerRadius: 20 + (frameThickness / 2)

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    color: "transparent"

    mask: Region {}

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "black"
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill

            PathRectangle {
                x: 0
                y: 0
                width: window.width
                height: window.height
            }

            PathRectangle {
                x: window.frameThickness
                y: window.frameThickness
                width: window.width - (window.frameThickness * 2)
                height: window.height - (window.frameThickness * 2)
                radius: window.cornerRadius
            }
        }
    }
}
