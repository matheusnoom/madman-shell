import QtQuick
import Quickshell

PanelWindow {
    id: win

    required property var modelData
    required property string screenName

    readonly property var empty: ({ app: "", summary: "", body: "", time: "", unread: false, urgent: false, actions: [] })

    screen: modelData
    anchors {
        top: true
        right: true
    }
    margins {
        // Hyprland already offsets below bar (6px gap + 50px zone); margin covers only the rest.
        top: Tokens.panelTop - Tokens.shadowPadTop - (Tokens.islandGap + Tokens.islandZone)
        right: Tokens.panelRight - Tokens.shadowPadX
    }
    exclusiveZone: 0
    color: "transparent"
    aboveWindows: true

    implicitWidth: Tokens.panelW + Tokens.shadowPadX * 2
    implicitHeight: card.implicitHeight + Tokens.shadowPadTop + Tokens.shadowPadBottom

    visible: Notifications.toast !== null && !ShellState.anyOpen

    function enter() {
        fadeIn.restart();
        slideIn.restart();
        card.restartDrain();
    }

    onVisibleChanged: if (visible)
        win.enter()

    Connections {
        target: Notifications
        function onToastChanged() {
            if (win.visible)
                win.enter();
        }
    }

    Item {
        id: anim
        anchors.fill: parent
        opacity: 0
        transform: Translate {
            id: slide
            x: 10
        }

        NumberAnimation {
            id: fadeIn
            target: anim
            property: "opacity"
            from: 0
            to: 1
            duration: Tokens.tSlow
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        NumberAnimation {
            id: slideIn
            target: slide
            property: "x"
            from: 10
            to: 0
            duration: Tokens.tSlow
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        Shadow {
            tx: card.x
            ty: card.y
            tw: card.width
            th: card.height
        }

        NotificationCard {
            id: card
            x: Tokens.shadowPadX
            y: Tokens.shadowPadTop
            width: Tokens.panelW
            modelData: Notifications.toast ? Notifications.toast : win.empty
            toast: true
            timeOverride: "agora"
            lifetime: Notifications.toastDuration
        }

        MouseArea {
            anchors.fill: card
            cursorShape: Qt.PointingHandCursor
            onClicked: Notifications.dismissToast()
        }
    }
}
