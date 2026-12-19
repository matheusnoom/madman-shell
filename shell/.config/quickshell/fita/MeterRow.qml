import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property string icon: ""
    property real value: 0
    property bool interactive: false
    property bool dimmed: false
    property string valueText: ""

    signal committed(real value)

    width: parent ? parent.width : 0
    implicitHeight: Tokens.sliderH

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: Tokens.sp2

        SvgIcon {
            name: root.icon
            color: Tokens.cTextDim
        }

        SegMeter {
            Layout.fillWidth: true
            value: root.value
            interactive: root.interactive
            dimmed: root.dimmed
            onCommitted: v => root.committed(v)
        }

        Label {
            visible: root.valueText !== ""
            text: root.valueText
            size: "micro"
            color: Tokens.cTextDim
        }
    }
}
