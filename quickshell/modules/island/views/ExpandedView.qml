import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell.Widgets

Item {
    id: view

    readonly property real ringSize: 64
    readonly property real ringStroke: 3
    readonly property real coverSize: 48
    readonly property real gapAngle: 95

    RowLayout {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      spacing: 8

        Item {
            id: coverWrap
            Layout.alignment: Qt.AlignLeft
            width: ringSize
            height: ringSize


            scale: coverArea.containsMouse ? 0.95 : 1.0

            Rectangle {
                anchors.centerIn: parent

                width: ringSize + 14
                height: ringSize + 14
                radius: height / 2

                color: coverArea.containsMouse ? Colors.alpha(Colors.colBg1, 0.4) : "transparent"

                MouseArea {
                    id: coverArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor

                    onClicked: islandWindow.dynamicIsland.toggleModal("media")
                }

                Behavior on color {
                    ColorAnimation { duration: 150 }
                }
            }

            Shape {
                anchors.fill: parent
                preferredRendererType: Shape.CurveRenderer

                // trilho
                ShapePath {
                    strokeColor: Colors.colBg2
                    strokeWidth: ringStroke
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: coverWrap.width / 2
                        centerY: coverWrap.height / 2
                        radiusX: (coverWrap.width - ringStroke) / 2
                        radiusY: (coverWrap.height - ringStroke) / 2
                        startAngle: 90 + gapAngle / 2
                        sweepAngle: 360 - gapAngle
                    }
                }

                // progresso
                ShapePath {
                    strokeColor: Colors.colBrightBlue
                    strokeWidth: ringStroke
                    fillColor: "transparent"
                    capStyle: ShapePath.RoundCap

                    PathAngleArc {
                        centerX: coverWrap.width / 2
                        centerY: coverWrap.height / 2
                        radiusX: (coverWrap.width - ringStroke) / 2
                        radiusY: (coverWrap.height - ringStroke) / 2
                        startAngle: 90 + gapAngle / 2
                        sweepAngle: (360 - gapAngle) * Media.progress

                        Behavior on sweepAngle {
                            NumberAnimation { duration: 150; easing.type: Easing.Linear }
                        }
                    }
                }
            }

            // capa
            ClippingRectangle {
                anchors.centerIn: parent
                width: coverSize
                height: coverSize
                radius: width / 2

                color: Colors.colBg1

                Image {
                    id: cover
                    anchors.fill: parent
                    source: Media.trackArtUrl
                    sourceSize: Qt.size(width * 2, height * 2)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    smooth: true
                    mipmap: true

                    RotationAnimator on rotation {
                        from: 0
                        to: 360
                        duration: 8000
                        loops: Animation.Infinite
                        running: true
                        paused: !Media.isPlaying
                    }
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

            // tempo na abertura do anel
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.bottom
                text: Media.position + "/" + Media.length
                color: Colors.colFg4
                font {
                    family: Fonts.sans
                    pixelSize: 10
                    weight: 600
                }
            }

            Behavior on scale {
                NumberAnimation { duration: 150; easing.type: Easing.OutQuad }
            }
        }

        Column {
            spacing: 6
            Layout.fillWidth: true
            RowLayout {
                spacing: 3
                Text {
                    Layout.maximumWidth: 120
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
                    visible: Media.hasPlayer && Media.trackArtist !== ""
                    text: "•"
                    color: Colors.colFg2
                    font {
                        family: Fonts.sans
                        pixelSize: 12
                        weight: 600
                    }
                }
                Text {
                    Layout.maximumWidth: 80
                    visible: Media.hasPlayer && Media.trackArtist !== ""
                    text: Media.trackArtist
                    color: Colors.colFg2
                    elide: Text.ElideRight
                    font {
                        family: Fonts.sans
                        pixelSize: 12
                        weight: 600
                    }
                }
            }
            RowLayout {
                spacing: 6

                Button {
                    Layout.preferredWidth: 24
                    Layout.preferredHeight: 24

                    enabled: Media.hasPlayer && Media.activePlayer.canGoPrevious
                    hoverEnabled: enabled

                    HoverHandler {
                      cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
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
                        color: parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4)
                        scale: parent.pressed ? 0.92 : parent.hovered ? 1.08 : 1

                        Behavior on scale {
                          NumberAnimation { duration: 150 }
                        }
                        Behavior on color {
                          ColorAnimation { duration: 150 }
                        }
                    }
                    onClicked: Media.previous()
                }
                Button {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32

                    enabled: Media.hasPlayer && Media.activePlayer.canPlay
                    hoverEnabled: enabled

                    HoverHandler {
                      cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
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
                        color: Media.isPlaying ? (parent.pressed ? Colors.alpha(Colors.colBrightBlue, 0.4) : parent.hovered ? Colors.alpha(Colors.colBrightBlue, 0.8) : Colors.alpha(Colors.colBrightBlue, 1.0)) : (parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4))
                        scale: Media.isPlaying ? (parent.pressed ? 1.07 : parent.hovered ? 1.25 : 1.16) : (parent.pressed ? 0.92 : parent.hovered ? 1.08 : 1)

                        Behavior on scale {
                          NumberAnimation { duration: 150 }
                        }
                        Behavior on radius {
                          NumberAnimation { duration: 150 }
                        }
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

                    HoverHandler {
                      cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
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
                        color: parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4)
                        scale: parent.pressed ? 0.92 : parent.hovered ? 1.08 : 1

                        Behavior on scale {
                          NumberAnimation { duration: 150 }
                        }
                        Behavior on color {
                          ColorAnimation { duration: 150 }
                        }
                    }
                    onClicked: Media.next()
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
                letterSpacing: -0.5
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
