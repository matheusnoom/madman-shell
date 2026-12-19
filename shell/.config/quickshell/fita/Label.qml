import QtQuick

Text {
    id: root

    property string size: "panel"
    property int px: 0
    property real tracking: 0

    readonly property int pixelSize: px > 0 ? px : (size === "bar" ? Tokens.fsBar : (size === "micro" ? Tokens.fsMicro : Tokens.fsPanel))

    font.family: Tokens.fontUi
    font.pixelSize: root.pixelSize
    font.letterSpacing: tracking * root.pixelSize

    // Lift single-line labels to the optical center of icons and modules.
    anchors.verticalCenterOffset: -0.045 * root.pixelSize
}
