import qs.services
import qs.theme
import Quickshell
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: view

    visible: Workspaces.hasNoTiledWindows

    anchors.bottom: true
    anchors.left: true
    anchors.right: true

    implicitHeight: 200
    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    color: "transparent"
    mask: Region {}

    Row {
        id: cava

        property int barCount: 96
        property int barWidth: 16

        spacing: Math.max(2, (view.width - (barCount * barWidth)) / (barCount - 1))
        height: parent.height

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -12

        property bool isSubscribed: view.visible

        onIsSubscribedChanged: {
            if (isSubscribed) Cava.subscribers++;
            else Cava.subscribers = Math.max(0, Cava.subscribers - 1);
        }

        Component.onDestruction: {
            if (isSubscribed) Cava.subscribers = Math.max(0, Cava.subscribers - 1);
        }

        readonly property var values: isSubscribed ? Cava.bars(barCount) : []

        Repeater {
            model: cava.barCount

            Rectangle {
                required property int index
                readonly property real level: (cava.values[index] || 0) / 100
                width: cava.barWidth
                radius: width / 2
                anchors.bottom: parent.bottom
                height: Math.max(1, ((cava.values[index] || 0) / 100) * cava.height)
                color: Colors.colBrightBlue
                opacity: 0.35 + level * 0.65
            }
        }
    }
}
