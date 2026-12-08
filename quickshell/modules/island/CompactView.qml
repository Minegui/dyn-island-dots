import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets

// Idle state: just the clock.
Item {
  id: view

  property real contentWidth: content.implicitWidth

  Behavior on contentWidth {
        NumberAnimation {
        duration: 150
        easing.type: Easing.OutCubic
    }
  }

  RowLayout {
    id: content

    anchors.centerIn: parent
    spacing: 7

    Text {
      id: label
      text: Clock.time

      Layout.alignment: Qt.AlignVCenter
      color: Colors.colFg0
      font {
        family: Fonts.sans
        pixelSize: 16
        weight: 600
      }
    }
  }
}
