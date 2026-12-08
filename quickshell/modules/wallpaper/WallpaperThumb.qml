import qs.theme
import Quickshell.Widgets
import QtQuick

// One wallpaper in the carousel. Position and size are derived from `position`,
// the (fractional) index of the item sitting in the middle of the stage:
//   - distance 0 is the selected item: full size, full opacity, centered;
//   - distance 1 and beyond are regular items, spaced `gap` apart.
// The offset formula keeps the gap between neighbours constant while an item
// grows or shrinks, so the carousel never jumps while it slides.
ClippingRectangle {
    id: thumb

    property int slot: 0
    property real position: 0
    property real centerX: 0
    property real centerY: 0
    property real smallWidth: 168
    property real bigWidth: 264
    property real gap: 16
    property real aspect: 9 / 16
    property int loadRange: 3

    property string title: ""
    property url source

    signal clicked()

    readonly property real distance: {
        var d = slot - position;
        if (count > 1) {
            d = ((d + count / 2) % count + count) % count - count / 2;
        }
        return d;
    }
    // 1 on the selected item, 0 from one slot away onwards.
    readonly property real proximity: Math.max(0, 1 - Math.abs(distance))
    readonly property real offset: distance * (smallWidth + gap) + (distance < 0 ? -1 : 1) * Math.min(Math.abs(distance), 1) * (bigWidth - smallWidth) / 2

    width: smallWidth + (bigWidth - smallWidth) * proximity
    height: width * aspect
    x: centerX + offset - width / 2
    y: centerY - height / 2
    z: proximity
    opacity: 0.5 + 0.5 * proximity
    // Nothing to draw (or decode) once the item is outside the stage.
    visible: x < (parent ? parent.width : 0) && x + width > 0

    radius: 14
    color: Colors.colBg1
    border.width: 2
    border.color: Colors.alpha(Colors.colBrightBlue, proximity)

    Accessible.role: Accessible.ListItem
    Accessible.name: title
    Accessible.selected: proximity > 0.5
    Accessible.onPressAction: thumb.clicked()

    Image {
        id: picture
        anchors.fill: parent
        // Unload what is far away so a large folder does not fill memory.
        source: Math.abs(thumb.distance) <= thumb.loadRange ? thumb.source : ""
        // Decode at thumbnail size, not at the wallpaper's full resolution.
        sourceSize.width: Math.ceil(thumb.bigWidth * 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        mipmap: true

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: picture.status === Image.Error
        text: Fonts.hasSymbols ? "broken_image" : "?"
        color: Colors.colFg4
        font.family: Fonts.hasSymbols ? Fonts.symbols : Fonts.sans
        font.pixelSize: 28
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: thumb.clicked()
    }
}
