import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts

// Hover state: large clock with the date underneath.
Item {
    id: view

    RowLayout {
        anchors.centerIn: parent
        spacing: 7

        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 0

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Clock.time
                color: Colors.colFg0
                font {
                    family: Fonts.sans
                    pixelSize: 24
                    weight: 700
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: Clock.dateLabel
                color: Colors.colFg4
                font {
                    family: Fonts.sans
                    pixelSize: 11
                    weight: 500
                }
            }
        }
    }
}
