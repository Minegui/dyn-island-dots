import qs.components
import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts

// One application in the launcher list. Used as a ListView delegate.
Rectangle {
    id: row

    required property var modelData
    required property int index

    property bool favorite: false
    readonly property bool selected: ListView.isCurrentItem

    signal launchRequested(string appId)
    signal favoriteToggled(string appId)

    width: Math.max(0, ListView.view.width - 12)
    height: 60
    radius: 15
    color: selected ? Colors.alpha(Colors.colBg0, 0.8) : rowMouse.containsMouse ? Colors.alpha(Colors.colBg0_h, 0.8) : "transparent"

    Accessible.role: Accessible.ListItem
    Accessible.name: modelData.name
    Accessible.description: modelData.description
    Accessible.selected: selected
    Accessible.onPressAction: row.launchRequested(row.modelData.id)

    MouseArea {
        id: rowMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        // Hover styling does not overwrite keyboard selection.
        onClicked: row.launchRequested(row.modelData.id)
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 8
        spacing: 12

        Item {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36

            Image {
                id: appIcon
                anchors.fill: parent
                source: Apps.iconSource(row.modelData.icon)
                sourceSize.width: 36
                sourceSize.height: 36
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                visible: status === Image.Ready
            }

            Rectangle {
                anchors.fill: parent
                visible: appIcon.status !== Image.Ready
                radius: 10
                color: Colors.colBg0
                Text {
                    anchors.centerIn: parent
                    text: row.modelData.name.charAt(0).toUpperCase()
                    textFormat: Text.PlainText
                    color: Colors.colFg0
                    font.family: Fonts.sans
                    font.pixelSize: 18
                    font.weight: 700
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: row.modelData.name
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Colors.colFg0
                font.family: Fonts.sans
                font.pixelSize: 14
                font.weight: 600
            }

            Text {
                Layout.fillWidth: true
                text: row.modelData.description
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Colors.colFg4
                font.family: Fonts.sans
                font.pixelSize: 11
            }
        }

        IconButton {
            text: "star"
            fallbackText: row.favorite ? "★" : "☆"
            checked: row.favorite
            accessibleLabel: (row.favorite ? "Remover dos favoritos: " : "Favoritar: ") + row.modelData.name
            onClicked: row.favoriteToggled(row.modelData.id)
        }
    }
}
