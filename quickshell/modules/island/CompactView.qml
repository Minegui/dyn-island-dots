import "../../services"
import "../../theme"
import QtQuick

// Idle state: just the clock.
Item {
    id: view

    property real contentWidth: label.implicitWidth * 2

    Text {
        id: label
        anchors.centerIn: parent
        text: Clock.time

        color: Colors.colFg0
        font {
            family: Fonts.sans
            pixelSize: 16
            weight: 600
        }
    }
}
