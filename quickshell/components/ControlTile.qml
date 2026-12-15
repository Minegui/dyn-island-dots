import qs.theme
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Toggle tile for the control center. `icon` is a Material Symbols ligature.
// Set `expandable` to show a chevron that emits `expandRequested` when clicked
// (e.g. to open a device list); clicking the rest of the tile toggles it.
Item {
    id: tile

    property string icon: ""
    property string label: ""
    property bool checked: false
    property bool expandable: false
    property bool compact: false   // small tile: icon on top, label below

    signal toggled()
    signal expandRequested()

    implicitHeight: compact ? 72 : 64
    implicitWidth: 100

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: 18
        color: tile.checked
            ? (toggleArea.containsMouse ? Colors.alpha(Colors.colBrightBlue, 0.8) : Colors.alpha(Colors.colBrightBlue, 1.0))
            : (toggleArea.containsMouse ? Colors.alpha(Colors.colBg0, 0.8) : Colors.alpha(Colors.colBg0, 0.6))
        scale: toggleArea.pressed ? 0.97 : 1.0

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on scale { NumberAnimation { duration: 100 } }
    }

    MouseArea {
        id: toggleArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: tile.toggled()
    }

    readonly property color fg: tile.checked ? Colors.colBg_h : Colors.colFg1

    // Wide tile: [icon] label            [>]
    RowLayout {
        visible: !tile.compact
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 8
        spacing: 10

        Text {
            text: tile.icon
            color: tile.fg
            font.family: Fonts.symbols
            font.pixelSize: 24
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            Layout.fillWidth: true
            text: tile.label
            color: tile.fg
            elide: Text.ElideRight
            font.family: Fonts.sans
            font.pixelSize: 14
            font.weight: 600
        }

        // Chevron has its own hit area so it doesn't trigger the toggle.
        Item {
            visible: tile.expandable
            Layout.preferredWidth: 32
            Layout.preferredHeight: 32
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                anchors.fill: parent
                radius: 10
                color: chevronArea.containsMouse
                    ? Qt.rgba(0, 0, 0, 0.15)
                    : "transparent"
            }

            Text {
                anchors.centerIn: parent
                text: "chevron_right"
                color: tile.fg
                font.family: Fonts.symbols
                font.pixelSize: 22
            }

            MouseArea {
                id: chevronArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: tile.expandRequested()
            }
        }
    }

    // Compact tile: icon on top, label below.
    ColumnLayout {
        visible: tile.compact
        anchors.centerIn: parent
        width: parent.width - 16
        spacing: 4

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: tile.icon
            color: tile.fg
            font.family: Fonts.symbols
            font.pixelSize: 24
        }

        Text {
            Layout.fillWidth: true
            text: tile.label
            color: tile.fg
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            font.family: Fonts.sans
            font.pixelSize: 12
            font.weight: 600
        }
    }
}
