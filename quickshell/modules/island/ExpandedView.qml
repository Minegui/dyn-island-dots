import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import Quickshell.Widgets

Item {
    id: view

    ClippingRectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 12
        anchors.bottomMargin: 12

        height: 64
        width: 280
        radius: 18

        color: Colors.alpha(Colors.colBg0, 0.8)

        MultiEffect {
            source: cover
            anchors.fill: parent
            blurEnabled: true
            blur: 1.0
            blurMax: 72
            brightness: 0.0
            saturation: 0.3
            clip: true
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 10

            ClippingRectangle {
                Layout.preferredWidth: 48
                Layout.preferredHeight: 48
                Layout.alignment: Qt.AlignTop
                radius: 10

                color: Colors.colBg1

                Image {
                    id: cover
                    anchors.fill: parent

                    source: Media.trackArtUrl
                    fillMode: Image.PreserveAspectCrop
                }

                Text {
                    anchors.centerIn: parent
                    visible: !Media.trackArtUrl || cover.status === Image.Error
                    text: Fonts.hasSymbols ? "music_note" : "?"
                    color: Colors.colFg4
                    font.family: Fonts.hasSymbols ? Fonts.symbols : Fonts.sans
                    font.pixelSize: 28
                }
            }

            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter
                Layout.fillWidth: true
                spacing: 3

                Text {
                    Layout.fillWidth: true
                    text: !Media.hasPlayer ? "Sem reprodução" : Media.trackTitle
                    color: !Media.hasPlayer ? Colors.colFg2 : Colors.colFg0
                    elide: Text.ElideRight
                    font {
                        family: Fonts.sans
                        pixelSize: 14
                        weight: 800
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: !Media.hasPlayer ? "" : Media.trackArtist
                    color: Colors.colFg2
                    elide: Text.ElideRight
                    font {
                        family: Fonts.sans
                        pixelSize: 12
                        weight: 300
                    }
                }
            }
            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter
                Layout.fillWidth: true
                spacing: 7

                Text {
                    Layout.alignment: Qt.AlignHCenter

                    text: !Media.hasPlayer ? "" : Media.position + " / " + Media.length
                    visible: Media.lengthRaw > 0
                    color: Colors.colFg2
                    font {
                        family: Fonts.sans
                        pixelSize: 12
                        weight: 300
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.fillWidth: true
                    spacing: 1

                    Button {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24

                        enabled: Media.hasPlayer && Media.activePlayer.canGoPrevious
                        hoverEnabled: enabled

                        MouseArea {
                          anchors.fill: parent
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                          acceptedButtons: Qt.NoButton
                        }

                        contentItem: Text {
                            text: "skip_previous"
                            font.family: Fonts.symbols
                            font.pixelSize: 18
                            font.variableAxes: { "FILL": 1 }
                            renderType: Text.NativeRendering
                            color: !enabled ? Colors.colFg2 : Colors.colFg0
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: height / 2
                            color: parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.4) : "transparent"

                          Behavior on color {
                            ColorAnimation { duration: 150 }
                          }
                        }
                        onClicked: Media.previous()
                    }
                    Button {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30

                        enabled: Media.hasPlayer && Media.activePlayer.canPlay
                        hoverEnabled: enabled

                        MouseArea {
                          anchors.fill: parent
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                          acceptedButtons: Qt.NoButton
                        }

                        contentItem: Text {
                            text: Media.isPlaying ? "pause" : "play_arrow"
                            font.family: Fonts.symbols
                            font.pixelSize: 20
                            font.variableAxes: { "FILL": 1 }
                            renderType: Text.NativeRendering
                            color: !enabled ? Colors.colFg2 : Colors.colFg0
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: height / 2
                            color: parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4)

                          Behavior on color {
                            ColorAnimation { duration: 150 }
                          }
                        }
                        onClicked: Media.togglePlaying()
                    }
                    Button {
                        Layout.preferredWidth: 24
                        Layout.preferredHeight: 24

                        enabled: Media.hasPlayer && Media.activePlayer.canGoNext
                        hoverEnabled: enabled

                        MouseArea {
                          anchors.fill: parent
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                          acceptedButtons: Qt.NoButton
                        }

                        contentItem: Text {
                            text: "skip_next"
                            font.family: Fonts.symbols
                            font.pixelSize: 16
                            font.variableAxes: { "FILL": 1 }
                            renderType: Text.NativeRendering
                            color: !enabled ? Colors.colFg2 : Colors.colFg0
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            radius: height / 2
                            color: parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.4) : "transparent"

                          Behavior on color {
                            ColorAnimation { duration: 150 }
                          }
                        }
                        onClicked: Media.next()
                    }
                }
            }
        }
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 3

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Clock.time
            color: Colors.colFg0
            font {
                family: Fonts.title
                pixelSize: 32
                weight: 900
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Clock.dateLabel
            color: Colors.colFg4
            font {
                family: Fonts.sans
                pixelSize: 12
                weight: 600
            }
        }
    }
}
