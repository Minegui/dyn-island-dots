import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts

Item {
    id: view

    ColumnLayout {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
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
            Layout.maximumWidth: parent.width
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
