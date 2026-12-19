import QtQuick

Column {
    id: root

    default property alias content: inner.data

    // Stagger applies to section children, not the section itself.
    readonly property var cascadeChildren: inner.children

    width: parent ? parent.width : 0
    spacing: 0

    Item {
        width: 1
        height: Tokens.sp3
    }

    Rectangle {
        width: parent.width
        height: 1
        color: Tokens.cLine
    }

    Item {
        width: 1
        height: Tokens.sp3
    }

    Column {
        id: inner
        width: parent.width
        spacing: 0
    }
}
