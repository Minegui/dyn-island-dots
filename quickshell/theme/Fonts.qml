pragma Singleton
import QtQuick

QtObject {
    readonly property string sans: "SF Pro Display"
    readonly property string symbols: "Material Symbols Rounded"
    readonly property string title: "Plus Jakarta Sans"

    // Falls back to plain glyphs when the icon font is not installed.
    readonly property bool hasSymbols: Qt.fontFamilies().indexOf(symbols) !== -1
}
