import qs.services
import qs.theme
import Quickshell.Widgets
import QtQuick
import QtQuick.Layouts

Item {
    id: view

    property real contentHeight: notification.implicitHeight

    RowLayout {
        id: notification
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        spacing: 12

        ClippingRectangle {
            Layout.preferredWidth: 48
            Layout.preferredHeight: 48
            Layout.alignment: Qt.AlignVCenter
            color: "transparent"
            radius: 16

            Image {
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

                visible: source !== "" && status === Image.Ready
            }
        }

        ColumnLayout {
            spacing: 4
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter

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

            Text {
                Layout.fillWidth: true
                Layout.preferredWidth: view.width
                Layout.preferredHeight: contentHeight
                text: Notifications.body
                textFormat: Text.PlainText
                wrapMode: Text.NoWrap
                elide: Text.ElideRight
                color: Colors.colFg4
                font {
                    family: Fonts.sans
                    pixelSize: 14
                }
            }
        }
    }
}
