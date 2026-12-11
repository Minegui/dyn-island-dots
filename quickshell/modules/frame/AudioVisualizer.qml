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

        property int barCount: 72
        property int barWidth: 16

        spacing: Math.max(2, (view.width - (barCount * barWidth)) / (barCount - 1))
        height: parent.height

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: -12

        opacity: 0.6

        property bool isSubscribed: view.visible

        onIsSubscribedChanged: {
            if (isSubscribed) Cava.subscribers++;
            else Cava.subscribers = Math.max(0, Cava.subscribers - 1);
        }

        Component.onDestruction: {
            if (isSubscribed) Cava.subscribers = Math.max(0, Cava.subscribers - 1);
        }

        Repeater {
            model: cava.isSubscribed ? Cava.bars(cava.barCount) : []

            Rectangle {
                width: cava.barWidth
                radius: width / 2
                anchors.bottom: parent.bottom
                height: Math.max(1, (modelData / 100) * cava.height)
                color: Colors.colFg4
            }
        }
    }
}
