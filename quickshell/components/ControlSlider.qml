import qs.theme
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Widgets

// Labelled slider card for the control center (volume, brightness, ...).
// `value` is normalized 0..1 and is only written by the user dragging;
// bind it to a service and react to `moved(value)` to write back.
Item {
    id: root

    property string icon: ""
    property string label: ""
    property alias value: slider.value
    property alias from: slider.from
    property alias to: slider.to

    signal moved(real value)

    implicitHeight: 32
    implicitWidth: 100

    Slider {
        id: slider

        anchors.fill: parent

        focusPolicy: Qt.NoFocus
        from: 0
        to: 1
        onMoved: root.moved(value)
        hoverEnabled: enabled
        HoverHandler {
          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        }

        background: ClippingRectangle {
            width: slider.availableWidth
            height: 32
            radius: 16
            color: Colors.alpha(Colors.colBg0, 0.6)

            Rectangle {
                width: slider.visualPosition * parent.width
                height: parent.height
                radius: 8
                color: Colors.colBrightBlue
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16

                Text {
                    visible: root.icon !== ""
                    text: root.icon
                    color: (slider.value < 0.1) ? Colors.colFg1 : Colors.colBg0
                    font.family: Fonts.symbols
                    font.pixelSize: 18
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: Math.round(slider.value * 100) + "%"
                    color: (slider.value < 0.9) ? Colors.colFg4 : Colors.colBg0
                    font.family: Fonts.sans
                    font.pixelSize: 12
                }
            }
        }

        handle: Rectangle {
            x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
            y: slider.topPadding + slider.availableHeight / 2 - height / 2
            width: 16
            height: 16
            radius: 8
            color: Colors.colFg1
            scale: slider.pressed ? 1.2 : 1.0
            visible: false

            Behavior on scale { NumberAnimation { duration: 100 } }
        }
    }
}
