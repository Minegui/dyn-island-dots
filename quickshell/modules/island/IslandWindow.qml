import Quickshell
import Quickshell.Wayland
import QtQuick

// Layer-shell window that hosts the DynamicIsland.
PanelWindow {
    id: window

    property bool barHidden: false
    property alias dynamicIsland: island

    anchors {
        top: true
        left: true
        right: true
    }
    // Keep the layer-surface size stable while the island animates. Resizing
    // a top-anchored layer on every animation frame makes the compositor
    // remap the surface and produces tearing/jumps around the island.
    implicitHeight: screen.height
    visible: !barHidden || island.modalOpen

    // A fixed layer avoids remapping the surface as contexts change.
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: island.modalOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    exclusionMode: ExclusionMode.Ignore
    color: "transparent"

    mask: Region {
        item: !window.visible ? null : (island.modalOpen || island.state === "expanded") ? outsideDismiss : island.state !== "volume" ? island : null
        radius: island.isExpanded ? 0 : island.radius
    }

    // Only the open launcher and wallpaper picker are modal. OSD input regions remain empty.
    MouseArea {
        id: outsideDismiss
        anchors.fill: parent
        enabled: island.isExpanded
        acceptedButtons: Qt.AllButtons
        onPressed: mouse => {
            // Padding inside the island must not behave like an outside click.
            var point = island.mapFromItem(outsideDismiss, mouse.x, mouse.y);
            if (!island.contains(point)){
                island.closeLauncher();
                island.closeWallpaper();
                island.closeExpand();
                island.closePowerMenu();
            }
        }
    }

    DynamicIsland {
        id: island

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: margin
        availableWidth: Math.max(1, window.width - 24)
        availableHeight: Math.max(1, window.screen.height - 24)
    }
}
