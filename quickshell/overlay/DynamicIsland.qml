import "../theme"
import Quickshell
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: island


    property bool isExpanded: mouseArea.containsMouse || (typeof timeMouseArea !== "undefined" && timeMouseArea.containsMouse) || (typeof dateMouseArea !== "undefined" && dateMouseArea.containsMouse)

    color: Colors.colBg0_h
    height: isExpanded ? 64 : 36
    width: isExpanded ? 540 : collapsedContent.contentWidth + 36
    radius: isExpanded ? 22 : 18

    border.color: '#88111212'
    border.width: 1

    Behavior on height { NumberAnimation { duration: 350; easing.type: Easing.OutQuart } }
    Behavior on width  { NumberAnimation { duration: 350; easing.type: Easing.OutQuart } }
    Behavior on radius { NumberAnimation { duration: 350; easing.type: Easing.OutQuart } }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
    }

    Item {
        id: collapsedContent

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 36

        property real contentWidth: collapsedClockText.implicitWidth * 2

        Text {
            id: collapsedClockText
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, "hh:mm")

            opacity: isExpanded ? 0.0 : 1.0
            visible: opacity > 0.0
            Behavior on opacity { NumberAnimation { duration: 200 } }

            color: Colors.colFg0
            font {
                family: "SF Pro Display"
                pixelSize: 16
                weight: 600
            }
        }
    }

    Item {
        id: expandedContent
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 72
        anchors.leftMargin: 16
        anchors.rightMargin: 16

        opacity: isExpanded ? 1.0 : 0.0
        visible: opacity > 0.0
        Behavior on opacity { NumberAnimation { duration: 200} }

        Item {
            id: centerSection
            anchors.centerIn: parent

            ColumnLayout {
                id: clockView
                anchors.centerIn: parent
                spacing: 0

                Text {
                        id: clockText
                        Layout.alignment: Qt.AlignHCenter
                        text: Qt.formatDateTime(clock.date, "hh:mm")
                        color: Colors.colFg0
                        font {
                            family: "SF Pro Display"
                            pixelSize: 24
                            weight: 700
                        }
                    }

                Text {
                        id: dateText
                        Layout.alignment: Qt.AlignHCenter

                        property var weekdays: [ "dom", "seg", "ter", "qua", "qui", "sex", "sáb" ]
                        property var months: [ "jan", "fev", "mar", "abr","mai", "jun", "jul", "ago", "set", "out", "nov", "dez" ]

                        text: weekdays[clock.date.getDay()] + ", " +
                        clock.date.getDate() + " de " +
                        months[clock.date.getMonth()]

                        color: Colors.colFg4
                        font {
                            family: "SF Pro Display"
                            pixelSize: 11
                            weight: 500
                        }
                    }
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}