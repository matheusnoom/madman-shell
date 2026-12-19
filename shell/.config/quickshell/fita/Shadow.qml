import QtQuick
import QtQuick.Effects

// The shadow draws outside its bounds; callers reserve padding around it.
Item {
    id: root

    property real tx: 0
    property real ty: 0
    property real tw: 0
    property real th: 0

    RectangularShadow {
        x: root.tx + 13
        y: root.ty + 2
        width: Math.max(0, root.tw - 26)
        height: Math.max(0, root.th - 16)
        offset: Qt.vector2d(0, 14)
        blur: 30
        spread: 0
        radius: 2
        color: Tokens.cShadow
    }
}
