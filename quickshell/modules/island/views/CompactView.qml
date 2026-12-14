import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

// Idle state: just the clock.
Item {
  id: view

  property real contentWidth: label.implicitWidth

  Behavior on contentWidth {
        NumberAnimation {
        duration: 150
        easing.type: Easing.OutCubic
    }
  }

  RowLayout {
    id: content

    anchors.fill: parent
    spacing: 7

    Text {
      id: label
      text: Clock.time

      Layout.alignment: Qt.AlignCenter
      color: Colors.colFg0
      font {
        family: Fonts.sans
        pixelSize: 16
        weight: 600
      }
    }
  }
}
