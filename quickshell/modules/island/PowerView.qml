import qs.services
import qs.theme
import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

FocusScope{
    id: view

    property real contentWidth: menu.implicitWidth
    property real contentHeight: menu.implicitHeight

    property bool active: false

    enabled: active
    focus: active
    clip: true

    function takeFocus(): void {
        Qt.callLater(function () {
            if (view.active)
                view.forceActiveFocus(Qt.OtherFocusReason);
        });
    }

    RowLayout {
        id: menu

        anchors.centerIn: parent
        spacing: 14

        Button {
          id: poweroff

          hoverEnabled: true

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.NoButton
          }

          onClicked: Quickshell.execDetached(["systemctl", "poweroff"])

          contentItem: Text {
            text: "power_settings_new"
            font.family: Fonts.symbols
            font.pixelSize: 32
            color: Colors.colFg0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
          }

          background: Rectangle {
            implicitWidth: 64
            implicitHeight: 64
            radius: 18
            color: poweroff.pressed ? Colors.colRed : ( poweroff.hovered ? Colors.colBrightRed : Colors.colBg0 )

            Behavior on color {
              ColorAnimation { duration: 150 }
            }
          }
        }

        Button {
          id: reboot

          hoverEnabled: true

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.NoButton
          }

          onClicked: Quickshell.execDetached(["systemctl", "reboot"])

          contentItem: Text {
            text: "restart_alt"
            font.family: Fonts.symbols
            font.pixelSize: 32
            color: Colors.colFg0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
          }

          background: Rectangle {
            implicitWidth: 64
            implicitHeight: 64
            radius: 18
            color: reboot.pressed ? Colors.colGreen : ( reboot.hovered ? Colors.colBrightGreen : Colors.colBg0 )

            Behavior on color {
              ColorAnimation { duration: 150 }
            }
          }
        }

        Button {
          id: logout

          hoverEnabled: true

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.NoButton
          }

          onClicked: Quickshell.execDetached(["hyprctl", "dispatch", "hl.dsp.exit()"])

          contentItem: Text {
            text: "logout"
            font.family: Fonts.symbols
            font.pixelSize: 32
            color: Colors.colFg0
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
          }

          background: Rectangle {
            implicitWidth: 64
            implicitHeight: 64
            radius: 18
            color: logout.pressed ? Colors.colBlue: ( logout.hovered ? Colors.colBrightBlue: Colors.colBg0 )

            Behavior on color {
              ColorAnimation { duration: 150 }
            }
          }
        }
    }
}
