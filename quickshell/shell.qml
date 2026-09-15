import "./overlay"
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

ShellRoot {
    id: root

    property bool isBarHidden: false

    IpcHandler {
        target: "launcher"
        function toggle(): void { island.toggleLauncher(); }
        function open(): void { island.openLauncher(); }
        function close(): void { island.closeLauncher(); }
        function isOpen(): bool { return island.launcherOpen; }
    }

    PanelWindow {
        id: mainWindow

        anchors {
            top: true
            left: true
            right: true
        }

        implicitHeight: screen.height
        exclusiveZone: root.isBarHidden ? 0 : 36
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        color: "transparent"

        mask: Region {}

        Rectangle {
            id: frame

            property int frameThickness: 0

            anchors.fill: parent
            anchors.margins: frameThickness - border.width
            color: "transparent"
            radius: 40 + frameThickness
            antialiasing: true
            border {
                color: "black"
                width: radius / 2
                pixelAligned: false
            }
        }
    }

    PanelWindow {
        id: islandWindow

        screen: mainWindow.screen
        anchors {
            top: true
            left: true
            right: true
        }
        // Keep the layer-surface size stable while the island animates. Resizing
        // a top-anchored layer on every animation frame makes the compositor
        // remap the surface and produces tearing/jumps around the island.
        implicitHeight: screen.height
        visible: !root.isBarHidden || island.launcherOpen

        // A fixed layer avoids remapping the surface as contexts change.
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: island.launcherOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        mask: Region {
            item: !islandWindow.visible ? null : island.launcherOpen ? outsideDismiss : island.state !== "volume" ? island : null
            radius: island.launcherOpen ? 0 : island.radius
        }

        // Only the open launcher is modal. OSD input regions remain empty.
        MouseArea {
            id: outsideDismiss
            anchors.fill: parent
            enabled: island.launcherOpen
            acceptedButtons: Qt.AllButtons
            onPressed: mouse => {
                // Padding inside the island must not behave like an outside click.
                var point = island.mapFromItem(outsideDismiss, mouse.x, mouse.y);
                if (!island.contains(point))
                    island.closeLauncher();
            }
        }

        DynamicIsland {
            id: island

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 10
            availableWidth: Math.max(1, islandWindow.width - 24)
            availableHeight: Math.max(1, islandWindow.screen.height - 24)
        }
    }
}

