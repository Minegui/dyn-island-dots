import "../../theme"
import QtQuick
import QtQuick.Layouts

// Volume OSD. `level` is normalized: 1 means 100%; amplified outputs may exceed it.
Item {
    id: view

    property real level: 0
    property bool muted: false

    RowLayout {
        anchors.centerIn: parent
        spacing: 10

        Text {
            readonly property var icons: ["volume_mute", "volume_down", "volume_up"]

            text: view.muted ? "no_sound" : icons[Math.min(Math.floor(view.level * 3), icons.length - 1)]
            Layout.alignment: Qt.AlignHCenter
            Layout.minimumWidth: 20
            Layout.maximumWidth: 20
            color: view.muted ? Colors.colBrightRed : Colors.colFg0
            font {
                family: Fonts.symbols
                pixelSize: 20
                weight: 600
            }
        }

        Rectangle {
            id: track
            width: 90
            implicitHeight: 5
            radius: width / 2
            color: Colors.colBg2

            Rectangle {
                width: track.width * (view.muted ? 0 : Math.min(1, view.level))
                height: track.height
                radius: track.radius
                color: view.muted ? Colors.colBrightRed : Colors.colBrightBlue
                Behavior on width {
                    NumberAnimation {
                        duration: 250
                        easing: Easing.OutCubic
                    }
                }
            }
        }

        Text {
            text: Math.round((view.muted ? 0 : view.level) * 100) + "%"
            Layout.alignment: Qt.AlignHCenter
            Layout.minimumWidth: 25
            Layout.maximumWidth: 25
            color: view.muted ? Colors.colFg4 : Colors.colFg0
            font {
                family: Fonts.sans
                pixelSize: 14
                weight: 700
            }
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
}
