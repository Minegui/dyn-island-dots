import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts

Item {
  id: view

  property real contentWidth: label.implicitWidth * 2

  Text {
    id: label

    text: "Workspace " + Workspaces.activeId
    anchors.centerIn: parent
    color: Colors.colFg0
    font {
      family: Fonts.sans
      pixelSize: 16
      weight: 600
    }
  }
}
