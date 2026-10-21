import "../../services"
import "../../theme"
import QtQuick
import QtQuick.Layouts

Item {
    id: view

    ColumnLayout {
        anchors.fill: parent
        spacing: 4

        Text {
            Layout.fillWidth: true
            text: Notifications.title
            textFormat: Text.PlainText
            elide: Text.ElideRight
            color: Colors.colFg0
            font {
                family: Fonts.sans
                pixelSize: 14
                weight: 700
            }
        }

        Text {
            Layout.fillWidth: true
            text: Notifications.body
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
            color: Colors.colFg4
            font {
                family: Fonts.sans
                pixelSize: 12
            }
        }
    }
}
