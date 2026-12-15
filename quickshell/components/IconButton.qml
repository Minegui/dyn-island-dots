import qs.theme
import QtQuick
import QtQuick.Controls

// Flat icon button. `text` is a Material Symbols ligature; `fallbackText` is
// shown instead when that font is not installed.
ToolButton {
    id: button

    property string accessibleLabel
    property string fallbackText: "×"
    property color enabledColor: Colors.colBrightYellow
    property color disabledColor: Colors.colFg3

    implicitWidth: 34
    implicitHeight: 34
    focusPolicy: Qt.NoFocus
    Accessible.name: accessibleLabel
    ToolTip.visible: hovered
    ToolTip.text: accessibleLabel
    ToolTip.delay: 600

    contentItem: Text {
        text: Fonts.hasSymbols ? button.text : button.fallbackText
        color: button.checked ? enabledColor : disabledColor
        font.family: Fonts.hasSymbols ? Fonts.symbols : "Sans Serif"
        font.pixelSize: 21
        font.variableAxes: !Font.hasSymbols ? { "FILL": button.checked ? 1 : 0 } : undefined
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    background: Rectangle {
        radius: 10
        color: button.hovered || button.down ? Colors.colBg2 : "transparent"
    }
}
