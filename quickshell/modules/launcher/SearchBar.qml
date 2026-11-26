import qs.components
import qs.theme
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: bar

    property alias text: field.text
    readonly property bool composing: field.inputMethodComposing

    // Raw key events from the field, so the launcher can handle navigation.
    signal keyPressed(var event)
    signal cleared()

    function focusField(): void {
        field.forceActiveFocus(Qt.OtherFocusReason);
    }

    function clear(): void {
        field.clear();
    }

    function selectAll(): void {
        field.selectAll();
    }

    implicitHeight: 46
    radius: 16
    color: Colors.alpha(Colors.colBg0_h, 0.8)
    border.width: 1
    border.color: Colors.alpha(Colors.colBg0_s, 0.8)

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 13
        anchors.rightMargin: 6
        spacing: 8

        Text {
            text: Fonts.hasSymbols ? "search" : "⌕"
            color: Colors.colFg0
            font.family: Fonts.hasSymbols ? Fonts.symbols : "Sans Serif"
            font.pixelSize: 22
        }

        TextField {
            id: field
            Layout.fillWidth: true
            Layout.fillHeight: true
            padding: 0
            focus: true
            selectByMouse: true
            placeholderText: "Buscar aplicativos…"
            placeholderTextColor: Colors.colFg4
            color: Colors.colFg0
            selectionColor: Colors.colBrightBlue
            selectedTextColor: Colors.colBg0_h
            font.family: Fonts.sans
            font.pixelSize: 15
            background: Item {}
            Accessible.name: "Buscar aplicativos"
            Keys.priority: Keys.BeforeItem
            Keys.onPressed: event => bar.keyPressed(event)
        }

        IconButton {
            visible: field.text.length > 0
            text: "backspace"
            accessibleLabel: "Limpar busca"
            onClicked: {
                field.clear();
                bar.cleared();
            }
        }
    }
}
