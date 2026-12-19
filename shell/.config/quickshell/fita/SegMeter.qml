import QtQuick

Item {
    id: root

    property real value: 0
    property int segments: 10
    property int segHeight: Tokens.segH
    property int gap: 3
    property bool interactive: false
    property bool dimmed: false
    property color onColor: Tokens.cAccent
    property color offColor: Tokens.cLineStrong

    // Live drag value; parent only receives the final value on release.
    property real dragValue: -1
    // Hold last released value until value catches up, so the meter does not snap back while the async process finishes.
    property real lastReleased: -1

    readonly property real shown: dragValue >= 0 ? dragValue : (lastReleased >= 0 ? lastReleased : value)

    signal committed(real value)

    implicitWidth: 100
    implicitHeight: segHeight

    onValueChanged: root.lastReleased = -1

    Row {
        anchors.fill: parent
        spacing: root.gap

        Repeater {
            model: root.segments

            Item {
                id: seg
                required property int index

                width: (root.width - root.gap * (root.segments - 1)) / root.segments
                height: root.segHeight

                readonly property real fill: Math.max(0, Math.min(1, root.shown * root.segments - index))

                Rectangle {
                    anchors.fill: parent
                    radius: 1
                    color: root.offColor
                }

                Rectangle {
                    width: seg.width * seg.fill
                    height: parent.height
                    radius: 1
                    color: root.onColor
                    visible: seg.fill > 0
                    opacity: root.dimmed ? 0.3 : 1
                }
            }
        }
    }

    MouseArea {
        id: drag
        anchors.fill: parent
        anchors.topMargin: -9
        anchors.bottomMargin: -9
        enabled: root.interactive
        cursorShape: Qt.PointingHandCursor

        function pick(mouse) {
            root.dragValue = Math.max(0, Math.min(1, mouse.x / root.width));
        }

        onPressed: mouse => drag.pick(mouse)
        onPositionChanged: mouse => {
            if (pressed)
                drag.pick(mouse);
        }
        onReleased: {
            if (root.dragValue >= 0) {
                root.lastReleased = root.dragValue;
                root.committed(root.dragValue);
            }
            root.dragValue = -1;
        }
    }
}
