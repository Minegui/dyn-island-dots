import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts

// Idle state: just the clock.
Item {
  id: view

  property real contentWidth: label.implicitWidth * 2

  RowLayout {
    anchors.centerIn: parent
    spacing: 7

    Text {
      id: label
      text: Clock.time

      Layout.alignment: Qt.AlignHCenter
      color: Colors.colFg0
      font {
        family: Fonts.sans
        pixelSize: 16
        weight: 600
      }
    }
  }
}
