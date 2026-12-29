import qs.services
import qs.theme
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Widgets

Item {
    id: view

    property bool active: false
    property bool lyricsMode: Lyrics.hasLyrics

    signal closeRequested()
    enabled: active
    clip: true

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 30
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 20

            ColumnLayout {
                Layout.preferredWidth: 176
                Layout.alignment: Qt.AlignTop
                spacing: 3

                ClippingRectangle {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredWidth: 172
                    Layout.preferredHeight: 172
                    radius: width / 2

                    border.width: 1
                    border.color: Colors.alpha(Colors.colBg0, 0.8)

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
                        font.pixelSize: 56
                    }
                }
                Item { Layout.preferredHeight: 6 }
                Text {
                    Layout.alignment: Qt.AlignCenter
                    Layout.maximumWidth: 164
                    text: !Media.hasPlayer ? "Sem reprodução" : Media.trackTitle
                    color: !Media.hasPlayer ? Colors.colFg2 : Colors.colFg0
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    font {
                        family: Fonts.sans
                        pixelSize: 14
                        weight: 800
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignCenter
                    Layout.maximumWidth: 164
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

            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true

                radius: 16
                color: Colors.alpha(Colors.colBg0, 0.4)
                border.width: 1
                border.color: Colors.alpha(Colors.colBg0, 0.2)

                Item {
                    id: customStack
                    anchors.fill: parent
                    property int currentIndex: lyricsMode ? 1 : 0

                    Item {
                        anchors.fill: parent
                        opacity: customStack.currentIndex === 0 ? 1 : 0
                        visible: opacity > 0
                        scale: customStack.currentIndex === 0 ? 1 : 0.96

                        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutQuad } }
                        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutQuad } }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 20
                            spacing: 12

                            Row {
                                id: miniCava
                                spacing: 4
                                Layout.preferredHeight: 80
                                Layout.alignment: Qt.AlignHCenter

                                property int barCount: 22

                                property bool isSubscribed: active && visible
                                onIsSubscribedChanged: {
                                    if (isSubscribed) Cava.subscribers++;
                                    else Cava.subscribers = Math.max(0, Cava.subscribers - 1);
                                }
                                Component.onDestruction: {
                                    if (isSubscribed) Cava.subscribers = Math.max(0, Cava.subscribers - 1);
                                }

                                readonly property var values: isSubscribed ? Cava.bars(barCount) : []

                                Repeater {
                                    model: miniCava.barCount

                                    Rectangle {
                                        required property int index
                                        readonly property real level: (miniCava.values[index] || 0) / 100
                                        width: 6
                                        radius: width / 2
                                        anchors.verticalCenter: parent.verticalCenter
                                        height: Math.max(4, level * miniCava.height)
                                        color: Colors.colBrightBlue
                                        opacity: 0.35 + level * 0.65
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 130
                                Layout.alignment: Qt.AlignBottom
                                clip: true

                                AnimatedImage {
                                    source: Qt.resolvedUrl("../../../assets/bocchi.gif")
                                    fillMode: Image.PreserveAspectCrop
                                    width: parent.width
                                    height: width * (implicitHeight / implicitWidth)
                                    anchors.bottom: parent.bottom
                                    anchors.horizontalCenter: parent.horizontalCenter

                                    paused: !Media.isPlaying
                                    cache: false
                                    asynchronous: true
                                }
                            }
                        }
                    }
                    Item {
                        anchors.fill: parent
                        opacity: customStack.currentIndex === 1 ? 1 : 0
                        visible: opacity > 0
                        scale: customStack.currentIndex === 1 ? 1 : 0.96

                        Behavior on opacity { NumberAnimation { duration: 200; easing.type: Easing.OutQuad } }
                        Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutQuad } }

                        ListView {
                            id: lyricsList
                            anchors.fill: parent
                            visible: Lyrics.hasLyrics
                            clip: true
                            model: Lyrics.lines
                            spacing: 10
                            topMargin: height / 2 - 20
                            bottomMargin: height / 2 - 20

                            boundsBehavior: Flickable.StopAtBounds
                            flickDeceleration: 3000
                            maximumFlickVelocity: 2500
                            cacheBuffer: 600

                            highlightRangeMode: ListView.ApplyRange
                            preferredHighlightBegin: height / 2 - 20
                            preferredHighlightEnd: height / 2 + 20
                            highlightMoveDuration: 250

                            property bool userScrolling: false

                            Timer {
                                id: resumeAutoScrollTimer
                                interval: 2500
                                onTriggered: {
                                    lyricsList.userScrolling = false
                                    if (Lyrics.currentIndex >= 0) {
                                        lyricsList.currentIndex = Lyrics.currentIndex
                                    }
                                }
                            }

                            Connections {
                                target: Lyrics
                                function onCurrentIndexChanged() {
                                    if (!lyricsList.userScrolling && Lyrics.currentIndex >= 0) {
                                        lyricsList.currentIndex = Lyrics.currentIndex
                                    }
                                }
                            }

                            Component.onCompleted: {
                                if (Lyrics.currentIndex >= 0) currentIndex = Lyrics.currentIndex
                            }

                            WheelHandler {
                                acceptedDevices: PointerDevice.Mouse
                                onWheel: (event) => {
                                    lyricsList.userScrolling = true
                                    resumeAutoScrollTimer.restart()
                                    lyricsList.flick(0, event.angleDelta.y * 5)
                                }
                            }

                            delegate: Text {
                                required property int index
                                required property var modelData

                                readonly property bool isCurrent: index === Lyrics.currentIndex

                                width: lyricsList.width - 32
                                anchors.horizontalCenter: parent ? parent.horizontalCenter : undefined
                                text: modelData.text
                                wrapMode: Text.WordWrap
                                horizontalAlignment: Text.AlignHCenter

                                color: isCurrent ? Colors.colFg0 : (lyricsArea.containsMouse ? Colors.colFg1 : Colors.colFg4)
                                opacity: isCurrent ? 1.0 : 0.45
                                font {
                                    family: Fonts.sans
                                    pixelSize: isCurrent ? 24 : 18
                                    weight: isCurrent ? 800 : 600
                                }

                                Behavior on opacity { NumberAnimation { duration: 180 } }
                                Behavior on color { ColorAnimation { duration: 180 } }

                                MouseArea {
                                    id: lyricsArea
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    hoverEnabled: true
                                    enabled: modelData.time >= 0 // Evita seek se for plainLyrics sem timestamp
                                    onClicked: {
                                        if (Media.activePlayer && Media.activePlayer.canSeek) {
                                            lyricsList.userScrolling = false
                                            resumeAutoScrollTimer.stop()
                                            Media.seek(modelData.time - Media.activePlayer.position);
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 32
                            visible: !Lyrics.hasLyrics
                            text: Lyrics.statusMessage !== "" ? Lyrics.statusMessage : "Nenhuma letra disponível"
                            color: Colors.colFg4
                            wrapMode: Text.WordWrap
                            horizontalAlignment: Text.AlignHCenter
                            font {
                                family: Fonts.sans
                                pixelSize: 13
                                weight: 600
                            }
                        }
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignBottom
            spacing: 6

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    Layout.preferredWidth: 32
                    horizontalAlignment: Text.AlignRight
                    text: Media.position
                    color: Colors.colFg4
                    font {
                        family: Fonts.sans
                        pixelSize: 10
                        weight: 600
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 24

                    Rectangle {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        height: 4
                        radius: height / 2
                        color: Colors.colBg2

                        Rectangle {
                            width: parent.width * (seekArea.pressed 
                                  ? Math.max(0, Math.min(1, (seekArea.mouseX - 6) / parent.width)) 
                                  : Media.progress)
                            height: parent.height
                            radius: parent.radius
                            color: Colors.colBrightBlue

                            Rectangle {
                                width: 11
                                height: 11
                                radius: width/2
                                color: Colors.colBrightBlue
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.horizontalCenter: parent.right
                                scale: (seekArea.containsMouse || seekArea.pressed) ? 1 : 0
                                opacity: scale

                                Behavior on scale {
                                    NumberAnimation { duration: 120; easing.type: Easing.OutQuad }
                                }
                            }
                        }
                    }
                    MouseArea {
                        id: seekArea
                        anchors.fill: parent
                        anchors.leftMargin: -6
                        anchors.rightMargin: -6
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true

                        onReleased: mouse => {
                            if (!Media.activePlayer || !Media.activePlayer.canSeek) return;
                            let barWidth = width - 12
                            let ratio = Math.max(0, Math.min(1, (mouse.x - 6) / barWidth));
                            let targetPos = ratio * Media.activePlayer.length;
                            Media.seek(targetPos - Media.activePlayer.position)
                        }
                    }
                }

                Text {
                    Layout.preferredWidth: 32
                    horizontalAlignment: Text.AlignLeft
                    text: Media.length
                    color: Colors.colFg4
                    font {
                        family: Fonts.sans
                        pixelSize: 10
                        weight: 600
                    }
                }
            }
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 36

                RowLayout {
                    anchors.fill: parent
                    spacing: 12

                    Button {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        enabled: Media.hasPlayer && Media.activePlayer.shuffleSupported
                        hoverEnabled: enabled
                        HoverHandler {
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        }
                        contentItem: Text {
                            text: "shuffle"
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
                            color: Media.shuffled ? (parent.pressed ? Colors.alpha(Colors.colBrightBlue, 0.4) : parent.hovered ? Colors.alpha(Colors.colBrightBlue, 0.6) : Colors.alpha(Colors.colBrightBlue, 0.8)) : (parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4))
                            scale: parent.pressed ? 0.92 : parent.hovered ? 1.08 : 1
                            Behavior on scale {
                              NumberAnimation { duration: 150 }
                            }
                            Behavior on color {
                              ColorAnimation { duration: 150 }
                            }
                        }
                        onClicked: Media.toggleShuffle()
                      }

                      Item { Layout.fillWidth: true }

                      Button {
                          Layout.preferredWidth: 30
                          Layout.preferredHeight: 30
                          enabled: Media.hasPlayer
                          hoverEnabled: enabled
                          HoverHandler {
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                          }
                          contentItem: Text {
                              text: "lyrics"
                              font.family: Fonts.symbols
                              font.pixelSize: 20
                              font.variableAxes: { "FILL": 0 }
                              renderType: Text.NativeRendering
                              color: !enabled ? Colors.colFg2 : Colors.colFg0
                              horizontalAlignment: Text.AlignHCenter
                              verticalAlignment: Text.AlignVCenter
                          }
                          background: Rectangle {
                              radius: height / 2
                              color: lyricsMode ? (parent.pressed ? Colors.alpha(Colors.colBrightBlue, 0.4) : parent.hovered ? Colors.alpha(Colors.colBrightBlue, 0.6) : Colors.alpha(Colors.colBrightBlue, 0.8)) : (parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4))
                              scale: parent.pressed ? 0.92 : parent.hovered ? 1.08 : 1
                              Behavior on scale {
                                NumberAnimation { duration: 150 }
                              }
                              Behavior on color {
                                ColorAnimation { duration: 150 }
                              }
                          }
                          onClicked: { lyricsMode = !lyricsMode; }
                      }

                      Button {
                          Layout.preferredWidth: 30
                          Layout.preferredHeight: 30
                          enabled: Media.hasPlayer && Media.activePlayer.loopSupported
                          hoverEnabled: enabled
                          HoverHandler {
                            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                          }
                          contentItem: Text {
                              readonly property var loopIcons: ["repeat_one", "repeat"]
                              text: (Media.loopState === 0) ? loopIcons[1] : loopIcons[Media.loopState - 1]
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
                              color: (Media.loopState > 0) ? (parent.pressed ? Colors.alpha(Colors.colBrightBlue, 0.4) : parent.hovered ? Colors.alpha(Colors.colBrightBlue, 0.6) : Colors.alpha(Colors.colBrightBlue, 0.8)) : (parent.pressed ? Colors.alpha(Colors.colBg0, 0.8) : parent.hovered ? Colors.alpha(Colors.colBg0, 0.6) : Colors.alpha(Colors.colBg0, 0.4))
                              scale: parent.pressed ? 0.92 : parent.hovered ? 1.08 : 1
                              Behavior on scale {
                                NumberAnimation { duration: 150 }
                              }
                              Behavior on color {
                                ColorAnimation { duration: 150 }
                              }
                          }
                          onClicked: Media.loopCycle()
                        }
                    }

                RowLayout {
                    anchors.centerIn: parent
                    spacing: 12

                    Button {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        enabled: Media.hasPlayer && Media.activePlayer.canGoPrevious
                        hoverEnabled: enabled
                        HoverHandler {
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        }
                        contentItem: Text {
                            text: "skip_previous"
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
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36
                        enabled: Media.hasPlayer && Media.activePlayer.canPlay
                        hoverEnabled: enabled
                        HoverHandler {
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        }
                        contentItem: Text {
                            text: Media.isPlaying ? "pause" : "play_arrow"
                            font.family: Fonts.symbols
                            font.pixelSize: 24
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
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        enabled: Media.hasPlayer && Media.activePlayer.canGoNext
                        hoverEnabled: enabled
                        HoverHandler {
                          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                        }
                        contentItem: Text {
                            text: "skip_next"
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
    }
}
