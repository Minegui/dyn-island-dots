import qs.services
import qs.components
import qs.theme
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: view

    property bool active: false
    property int contentHeight: content.implicitHeight

    signal closeRequested()
    enabled: active
    clip: true

    ColumnLayout {
        id: content

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20
        spacing: 10

        RowLayout {
            Layout.fillWidth: true

            Text {
                text: "Control Center"
                color: Colors.colFg0
                font.family: Fonts.sans
                font.pixelSize: 16
                font.weight: 600
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 10

        }

    }
}
