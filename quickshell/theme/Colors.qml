pragma Singleton
import QtQuick

QtObject {
    readonly property color colBg_h:         "#141617"
    readonly property color colBg0_h:        "#1d2021"
    readonly property color colBg0_s:        "#32302f"
    readonly property color colBg0:          "#282828"
    readonly property color colBg1:          "#3c3836"
    readonly property color colBg2:          "#504945"
    readonly property color colBg3:          "#665c54"
    readonly property color colBg4:          "#7c6f64"
                                             
    readonly property color colFg0:          "#fbf1c7"
    readonly property color colFg1:          "#ebdbb2"
    readonly property color colFg2:          "#d5c4a1"
    readonly property color colFg3:          "#bdae93"
    readonly property color colFg4:          "#a89984"
                                             
    readonly property color colRed:          "#cc241d"  
    readonly property color colGreen:        "#98971a"
    readonly property color colYellow:       "#d79921"
    readonly property color colBlue:         "#458588"
    readonly property color colPurple:       "#b16286"
    readonly property color colAqua:         "#689d6a"
    readonly property color colGray:         "#a89984"

    readonly property color colBrightRed:    "#fb4934"
    readonly property color colBrightGreen:  "#b8bb26"
    readonly property color colBrightYellow: "#fabd2f"
    readonly property color colBrightBlue:   "#83a598"
    readonly property color colBrightPurple: "#d3869b"
    readonly property color colBrightAqua:   "#8ec07c"
    readonly property color colBrightGray:   "#928374"

    function alpha(baseColor, alphaValue) {
      return Qt.rgba(baseColor.r, baseColor.g, baseColor.b, alphaValue);
    }
}
