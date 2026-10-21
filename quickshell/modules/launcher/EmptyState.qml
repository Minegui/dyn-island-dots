import "../../theme"
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: empty

    property string title: ""
    property string hint: ""

    spacing: 8

    Text {
        Layout.fillWidth: true
        text: empty.title
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: Colors.colFg1
        font.family: Fonts.sans
        font.pixelSize: 16
        font.weight: 600
    }

    Text {
        Layout.fillWidth: true
        text: empty.hint
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        color: Colors.colFg4
        font.family: Fonts.sans
        font.pixelSize: 12
    }
}
