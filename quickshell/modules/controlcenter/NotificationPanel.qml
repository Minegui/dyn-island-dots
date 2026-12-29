import qs.services
import qs.components
import qs.theme
import Quickshell.Widgets
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Notification history card for the control center: header with a clear
// button, then a list of past notifications with their actions.
Rectangle {
    id: panel

    radius: 22
    color: Colors.alpha(Colors.colBg0_h, 0.6)
    border.color: Colors.alpha(Colors.colBg0, 0.6)
    border.width: 1

    // Ticks so "5 min" labels stay fresh while the panel is open.
    property int now: Math.floor(Date.now() / 1000)

    Timer {
        interval: 30000
        running: panel.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: panel.now = Math.floor(Date.now() / 1000)
    }

    function ago(t: int): string {
        const d = Math.max(0, panel.now - t);
        if (d < 60)
            return "agora";
        if (d < 3600)
            return Math.floor(d / 60) + " min";
        if (d < 86400)
            return Math.floor(d / 3600) + " h";
        return Qt.formatDateTime(new Date(t * 1000), "dd/MM");
    }

    // Actions worth a button: "default" is triggered by clicking the card itself.
    function buttonActions(json: string): var {
        try {
            return JSON.parse(json).filter(a => a.identifier !== "default" && a.text !== "");
        } catch (e) {
            return [];
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        anchors.bottomMargin: 12
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Text {
                Layout.fillWidth: true
                text: "Notificações"
                color: Colors.colFg1
                font.family: Fonts.sans
                font.pixelSize: 16
                font.weight: 600
            }

            // Lit (blue) only while there is something to clear.
            IconButton {
                text: "clear_all"
                fallbackText: "🗑"
                accessibleLabel: "Limpar histórico"
                enabledColor: Colors.colBrightBlue
                enabled: Notifications.count > 0
                checked: enabled
                opacity: enabled ? 1 : 0.4
                Layout.topMargin: -6
                Layout.bottomMargin: -6
                onClicked: Notifications.clearHistory()
            }
        }

        // Wrapper so the empty-state text isn't inside the ListView's scrolling content.
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ListView {
                id: list

                anchors.fill: parent
                clip: true
                spacing: 8
                boundsBehavior: Flickable.StopAtBounds
                model: Notifications.history

                // Only a fade on removal. `add`/`displaced` transitions that animate `y`
                // pinned items at their pre-layout position (cards overlapped) because a
                // delegate's height settles after its text wraps.
                remove: Transition {
                    NumberAnimation { property: "opacity"; to: 0; duration: 150 }
                }

                delegate: Item {
                    id: entry

                    // Copied out because `model` is shadowed inside the inner Repeater.
                    readonly property int nid: model.nid
                    readonly property bool clickable: model.live && Notifications.hasDefaultAction(model.nid)
                    readonly property var buttons: panel.buttonActions(model.actionsJson)
                    // Whole body + action buttons instead of 3 lines. Per card, and reset
                    // whenever the card is recreated (e.g. the app updated it).
                    property bool expanded: false
                    readonly property bool hasButtons: model.live && buttons.length > 0
                    readonly property bool canExpand: expanded || bodyText.truncated || hasButtons

                    width: ListView.view.width
                    height: card.implicitHeight

                    Rectangle {
                        id: card

                        anchors.left: parent.left
                        anchors.right: parent.right
                        implicitHeight: cardColumn.implicitHeight + 20
                        radius: 16
                        color: Colors.alpha(Colors.colBg1, cardArea.containsMouse ? 0.95 : 0.7)
                        border.width: model.critical ? 1 : 0
                        border.color: Colors.colBrightRed

                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    // Clicking the card runs the app's default action (e.g. focus the chat).
                    MouseArea {
                        id: cardArea
                        anchors.fill: card
                        hoverEnabled: true
                        cursorShape: entry.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
                        onClicked: if (entry.clickable) Notifications.invokeDefault(model.nid)
                    }

                    RowLayout {
                        id: cardRow

                        anchors.left: card.left
                        anchors.right: card.right
                        anchors.top: card.top
                        anchors.margins: 10
                        spacing: 10

                        // Icon: avatar/image, else the app icon, else a generic bell.
                        ClippingRectangle {
                            Layout.preferredWidth: 36
                            Layout.preferredHeight: 36
                            Layout.alignment: Qt.AlignTop
                            radius: 12
                            color: Colors.colBg2

                            Image {
                                id: mainImage
                                anchors.fill: parent
                                fillMode: Image.PreserveAspectCrop
                                source: Notifications.iconSource(model.image)
                                visible: source !== "" && status === Image.Ready
                            }

                            Image {
                                id: appImage
                                anchors.fill: parent
                                fillMode: Image.PreserveAspectFit
                                source: Notifications.iconSource(model.appIcon)
                                visible: !mainImage.visible && source !== "" && status === Image.Ready
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: !mainImage.visible && !appImage.visible
                                text: "notifications"
                                color: Colors.colFg4
                                font.family: Fonts.symbols
                                font.pixelSize: 20
                            }
                        }

                        ColumnLayout {
                            id: cardColumn

                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    Layout.fillWidth: true
                                    text: (model.appName !== "" ? model.appName : "Notificação") + " · " + panel.ago(model.time)
                                    color: Colors.colFg4
                                    elide: Text.ElideRight
                                    font.family: Fonts.sans
                                    font.pixelSize: 11
                                }

                                // Small expand/collapse button, only when there is more to show.
                                // Hidden with opacity, not `visible`: canExpand depends on
                                // bodyText.truncated, so it must not change the layout.
                                IconButton {
                                    opacity: entry.canExpand ? 1 : 0
                                    enabled: entry.canExpand
                                    text: entry.expanded ? "expand_less" : "expand_more"
                                    fallbackText: entry.expanded ? "▴" : "▾"
                                    accessibleLabel: entry.expanded ? "Recolher" : "Expandir"
                                    implicitWidth: 22
                                    implicitHeight: 22
                                    // Keep the header line as tall as the text beside it.
                                    Layout.topMargin: -4
                                    Layout.bottomMargin: -4
                                    onClicked: entry.expanded = !entry.expanded
                                }

                                // Dismiss this entry.
                                Text {
                                    text: "close"
                                    color: closeArea.containsMouse ? Colors.colFg0 : Colors.colFg4
                                    font.family: Fonts.symbols
                                    font.pixelSize: 16
                                    opacity: cardArea.containsMouse || closeArea.containsMouse ? 1 : 0

                                    Behavior on opacity { NumberAnimation { duration: 120 } }

                                    MouseArea {
                                        id: closeArea
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Notifications.remove(model.nid)
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: model.title.replace(/\s+/g, " ").trim()
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                color: Colors.colFg0
                                font.family: Fonts.sans
                                font.pixelSize: 13
                                font.weight: 700
                            }

                            Text {
                                id: bodyText

                                Layout.fillWidth: true
                                visible: text !== ""
                                text: model.body
                                textFormat: Text.PlainText
                                wrapMode: Text.WordWrap
                                maximumLineCount: entry.expanded ? 2147483647 : 3
                                elide: Text.ElideRight
                                color: Colors.colFg2
                                font.family: Fonts.sans
                                font.pixelSize: 12
                            }

                            // Action buttons (only expanded, and while the app's notification is still open).
                            // A RowLayout, not a Flow: Flow under-reports its height when it
                            // wraps, which made cards overlap.
                            RowLayout {
                                Layout.fillWidth: true
                                Layout.topMargin: 4
                                visible: entry.expanded && entry.hasButtons
                                spacing: 6

                                Repeater {
                                    model: entry.buttons

                                    delegate: Rectangle {
                                        id: actionButton

                                        required property var modelData

                                        implicitWidth: actionLabel.implicitWidth + 20
                                        implicitHeight: 28
                                        radius: 10
                                        color: actionArea.containsMouse
                                            ? Colors.alpha(Colors.colBrightBlue, 0.45)
                                            : Colors.alpha(Colors.colBrightBlue, 0.25)

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Text {
                                            id: actionLabel
                                            anchors.centerIn: parent
                                            text: actionButton.modelData.text
                                            color: Colors.colFg0
                                            font.family: Fonts.sans
                                            font.pixelSize: 12
                                            font.weight: 600
                                        }

                                        MouseArea {
                                            id: actionArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: Notifications.invokeAction(entry.nid, actionButton.modelData.identifier)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: Notifications.count === 0
                text: "Nenhuma notificação"
                color: Colors.colFg4
                font.family: Fonts.sans
                font.pixelSize: 13
            }
        }
    }
}
