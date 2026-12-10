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

    signal closeRequested()

    property bool active: false
    property int currentIndex: 0
    readonly property var buttons: [poweroff, reboot, logout]

    enabled: active
    focus: active
    clip: true

    function takeFocus(): void {
        Qt.callLater(function () {
            if (view.active)
                view.forceActiveFocus(Qt.OtherFocusReason);
        });
    }

    function move(delta: int): void {
        currentIndex = (currentIndex + delta + buttons.length) % buttons.length;
    }

    function handleKey(event): void {
        if (!active)
            return;
        var shift = (event.modifiers & Qt.ShiftModifier) !== 0;
        var blocked = (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)) !== 0;
        if (event.key === Qt.Key_Escape) {
            closeRequested();
        } else if (blocked) {
            return;
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_L || (event.key === Qt.Key_Tab && !shift)) {
            move(1);
        } else if (event.key === Qt.Key_Left || event.key === Qt.Key_H || event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && shift)) {
            move(-1);
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            if (!event.isAutoRepeat)
                buttons[currentIndex].animateClick();
        } else {
            return;
        }
        event.accepted = true;
    }

    Keys.onPressed: event => handleKey(event)

    onActiveChanged: {
        if (active) {
            currentIndex = 0;
            takeFocus();
        }
    }

    RowLayout {
        id: menu

        anchors.centerIn: parent
        spacing: 14

        Button {
          id: poweroff

          hoverEnabled: true
          focusPolicy: Qt.NoFocus
          readonly property bool selected: view.currentIndex === 0
          onHoveredChanged: if (hovered) view.currentIndex = 0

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
            color: poweroff.pressed ? Colors.colRed : ( (poweroff.hovered || poweroff.selected ) ? Colors.colBrightRed : Colors.colBg0 )
            scale: poweroff.pressed ? 0.92 : ( (poweroff.hovered || poweroff.selected ) ? 1.12 : 1.0 )

            Behavior on scale {
              NumberAnimation { duration: 150 }
            }
            Behavior on color {
              ColorAnimation { duration: 150 }
            }
          }
        }

        Button {
          id: reboot

          hoverEnabled: true
          focusPolicy: Qt.NoFocus
          readonly property bool selected: view.currentIndex === 1
          onHoveredChanged: if (hovered) view.currentIndex = 1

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
            color: reboot.pressed ? Colors.colGreen : ( (reboot.hovered || reboot.selected) ? Colors.colBrightGreen : Colors.colBg0 )
            scale: reboot.pressed ? 0.92 : ( (reboot.hovered || reboot.selected ) ? 1.12 : 1.0 )

            Behavior on scale {
              NumberAnimation { duration: 150 }
            }

            Behavior on color {
              ColorAnimation { duration: 150 }
            }
          }
        }

        Button {
          id: logout

          hoverEnabled: true
          focusPolicy: Qt.NoFocus
          readonly property bool selected: view.currentIndex === 2
          onHoveredChanged: if (hovered) view.currentIndex = 2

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
            color: logout.pressed ? Colors.colBlue: ( (logout.hovered || logout.selected) ? Colors.colBrightBlue: Colors.colBg0 )
            scale: logout.pressed ? 0.92 : ( (logout.hovered || logout.selected ) ? 1.12 : 1.0 )

            Behavior on scale {
              NumberAnimation { duration: 150 }
            }

            Behavior on color {
              ColorAnimation { duration: 150 }
            }
          }
        }
    }
}
