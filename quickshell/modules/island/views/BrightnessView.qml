import qs.theme
import QtQuick
import QtQuick.Layouts

// Brightness OSD. `level` is normalized 0..1.
Item {
    id: view

    property real level: 0

    RowLayout {
        anchors.centerIn: parent
        spacing: 10

        Text {
            readonly property var icons: ["brightness_empty", "brightness_4", "brightness_5", "brightness_6", "brightness_7", ]

            text: icons[Math.min(Math.floor(view.level * icons.length), icons.length - 1)]
            Layout.alignment: Qt.AlignHCenter
            Layout.minimumWidth: 20
            Layout.maximumWidth: 20
            color: Colors.colFg0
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
                width: track.width * Math.min(1, Math.max(0, view.level))
                height: track.height
                radius: track.radius
                color: Colors.colBrightBlue
                Behavior on width {
                    NumberAnimation {
                        duration: 250
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }

        Text {
            text: Math.round(Math.min(1, Math.max(0, view.level)) * 100) + "%"
            Layout.alignment: Qt.AlignHCenter
            Layout.minimumWidth: 25
            Layout.maximumWidth: 25
            color: Colors.colFg0
            font {
                family: Fonts.sans
                pixelSize: 14
                weight: 700
            }
        }
    }
}
