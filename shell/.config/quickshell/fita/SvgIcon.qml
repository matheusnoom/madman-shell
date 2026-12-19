import QtQuick
import QtQuick.Shapes

// Stroke inherits text color (currentColor).
Item {
    id: root

    property string name: ""
    property real size: Tokens.iconPanel
    property color color: Tokens.cTextDim

    implicitWidth: size
    implicitHeight: size

    readonly property var paths: Icons.get(name)

    Repeater {
        model: root.paths

        Shape {
            required property var modelData

            // Box is already at final size, so scale from the top-left
            // corner maps 0..24 path units onto 0..size exactly.
            width: root.size
            height: root.size
            transform: Scale {
                origin.x: 0
                origin.y: 0
                xScale: root.size / 24
                yScale: root.size / 24
            }
            preferredRendererType: Shape.CurveRenderer
            antialiasing: true

            ShapePath {
                strokeColor: modelData.fill ? "transparent" : root.color
                fillColor: modelData.fill ? root.color : (modelData.bg ? Tokens.cRaised : "transparent")
                strokeWidth: 1.6
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                PathSvg {
                    path: modelData.d
                }
            }
        }
    }
}
