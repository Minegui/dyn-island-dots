import QtQuick
import QtQuick.Effects 

Item {
    id: root
    
    property bool glow: false
    property color effectColor: "#89111111"
    
    anchors.fill: parent
    z: -1

    RectangularShadow {
        id: shadowCore
        anchors.fill: parent
        
        radius: (parent && parent.hasOwnProperty("radius")) ? parent.radius : 0
        
        blur: glow ? 14 : 24
        spread: glow ? 2 : 2
        color: root.effectColor
        opacity: 1.0
        
        offset.x: 0
        offset.y: root.glow ? 0 : 4
    }
}
