import "./modules/frame"
import "./modules/island"
import "./services"
import Quickshell

// Entry point only: wires services and top-level windows together.
//   services/  state and logic, no visuals
//   modules/   what is drawn, one directory per feature
//   components/ small reusable controls
//   theme/     colors and fonts
ShellRoot {
    id: root

    property bool isBarHidden: false

    LauncherIpc {
        controller: islandWindow.dynamicIsland
    }

    FrameWindow {
        id: frameWindow
        barHidden: root.isBarHidden
    }

    IslandWindow {
        id: islandWindow
        screen: frameWindow.screen
        barHidden: root.isBarHidden
    }
}
