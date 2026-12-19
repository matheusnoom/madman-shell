import QtQuick

MouseArea {
    id: root

    signal activated

    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    activeFocusOnTab: true

    onClicked: {
        root.forceActiveFocus();
        root.activated();
    }

    Keys.onPressed: event => {
        if (event.key === Qt.Key_Enter || event.key === Qt.Key_Return || event.key === Qt.Key_Space) {
            root.activated();
            event.accepted = true;
        }
    }
}
