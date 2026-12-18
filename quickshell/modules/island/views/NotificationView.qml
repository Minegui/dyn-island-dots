import qs.services
import qs.components
import qs.theme
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: view

    property real contentHeight: notification.implicitHeight

    // Show the whole body and the action buttons instead of a single elided line.
    property bool expanded: false
    // Longest the expanded body gets before it scrolls.
    property int maxBodyHeight: 180

    // "default" is what a click on the notification does, so it gets no button of its own.
    readonly property var buttonActions: Notifications.currentActions.filter(
        a => a.identifier !== "default" && a.text !== "")
    readonly property bool hasActions: Notifications.currentLive && buttonActions.length > 0
    readonly property bool canExpand: expanded || bodyText.truncated || hasActions

    // A new notification starts collapsed, and so does the next one after this one is gone.
    onVisibleChanged: if (!visible) expanded = false

    Connections {
        target: Notifications

        function onShown() {
            view.expanded = false;
        }
    }

    RowLayout {
        id: notification
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        spacing: 12

        ClippingRectangle {
            id: iconBox

            // Hidden (and so not given any space by the layout) when there is no icon.
            // Based on the Image's own state: its `visible` would depend on this item's.
            visible: icon.source !== "" && icon.status === Image.Ready
            Layout.preferredWidth: 48
            Layout.preferredHeight: 48
            Layout.alignment: Qt.AlignVCenter
            color: "transparent"
            radius: 16

            Image {
                id: icon
                anchors.fill: parent
                fillMode: Image.PreserveAspectCrop

                source: {
                    if (Notifications.appIcon !== "") {
                        return Notifications.appIcon.startsWith("/") || Notifications.appIcon.includes("://")
                            ? Notifications.appIcon
                            : Quickshell.iconPath(Notifications.appIcon, true);
                    }
                    if (Notifications.image !== undefined && Notifications.image !== "") {
                        return Notifications.image.startsWith("/") || Notifications.image.includes("://")
                            ? Notifications.image
                            : Quickshell.iconPath(Notifications.image, true);
                    }
                    return "";
                }
            }
        }

        ColumnLayout {
            spacing: 4
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            // Without the icon the text would sit right at the island's 16px content
            // margin, too close to the rounded ends (radius 28). Pad both sides.
            Layout.leftMargin: iconBox.visible ? 0 : 12
            Layout.rightMargin: iconBox.visible ? 0 : 12

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    Layout.fillWidth: true
                    text: Notifications.title.replace(/\s+/g, " ").trim()
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    color: Colors.colFg0
                    font {
                        family: Fonts.sans
                        pixelSize: 16
                        weight: 700
                    }
                }

                // Small expand/collapse button; only when there is more to show.
                IconButton {
                    visible: view.canExpand
                    text: view.expanded ? "expand_less" : "expand_more"
                    fallbackText: view.expanded ? "▴" : "▾"
                    accessibleLabel: view.expanded ? "Recolher" : "Expandir"
                    implicitWidth: 24
                    implicitHeight: 24
                    // Don't make the collapsed popup taller than the title line.
                    Layout.topMargin: -2
                    Layout.bottomMargin: -2
                    onClicked: view.expanded = !view.expanded
                }
            }

            // The body lives in a Flickable so a very long one scrolls once expanded instead
            // of growing the island past the screen. Text has an explicit width here (not a
            // layout-managed one), so its implicitHeight already reflects the wrapping.
            Flickable {
                id: bodyFlick

                Layout.fillWidth: true
                Layout.preferredHeight: view.expanded
                    ? Math.min(bodyText.implicitHeight, view.maxBodyHeight)
                    : bodyText.implicitHeight
                contentWidth: width
                contentHeight: bodyText.implicitHeight
                clip: true
                interactive: view.expanded && contentHeight > height
                boundsBehavior: Flickable.StopAtBounds

                Text {
                    id: bodyText

                    width: bodyFlick.width
                    // Collapsed: always one line, even if the body has line breaks.
                    text: view.expanded ? Notifications.body : Notifications.body.replace(/\s*\n\s*/g, " ")
                    textFormat: Text.PlainText
                    wrapMode: view.expanded ? Text.Wrap : Text.NoWrap
                    elide: view.expanded ? Text.ElideNone : Text.ElideRight
                    color: Colors.colFg4
                    font {
                        family: Fonts.sans
                        pixelSize: 14
                    }
                }
            }

            // Action buttons, only while expanded and while the app still has it open.
            RowLayout {
                visible: view.expanded && view.hasActions
                Layout.fillWidth: true
                Layout.topMargin: 6
                spacing: 8

                Repeater {
                    model: view.buttonActions

                    delegate: Rectangle {
                        id: actionButton

                        required property var modelData

                        implicitWidth: actionLabel.implicitWidth + 24
                        implicitHeight: 30
                        radius: 12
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
                            font.pixelSize: 13
                            font.weight: 600
                        }

                        MouseArea {
                            id: actionArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notifications.invokeAction(Notifications.currentId, actionButton.modelData.identifier)
                        }
                    }
                }

                Item { Layout.fillWidth: true }
            }
        }
    }
}
