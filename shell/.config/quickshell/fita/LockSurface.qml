import QtQuick
import Quickshell

// Lock screen composition: backdrop, clock/status and auth form.
// Backend is injected by the caller: session PAM (Lock.qml) or greetd (greeter.qml).
Item {
    id: root

    property var lockSurface: null
    property string userText: ""
    property bool userEditable: false
    property bool wrongPassword: false
    property bool authError: false
    property bool ready: false
    property bool viaSuspend: false
    property string wallpaperSource: ""
    // Empty by default. Lock.qml injects battery text; the greeter copy of
    // these files must not depend on Battery.qml, which is not installed there.
    property string batteryText: ""
    // Open serial: increment to clear field and refocus.
    property int lockSerial: 0
    // Error serial: increment to trigger shake (handled inside LockField).
    property int errorSerial: 0

    signal submitPassword(string password)
    signal submitCredentials(string username, string password)
    signal passwordEdited()

    readonly property bool primary: {
        if (!lockSurface || !lockSurface.screen)
            return true;
        const screens = Quickshell.screens;
        if (screens.length === 0 || !screens[0])
            return true;
        return lockSurface.screen.name === screens[0].name;
    }

    readonly property real cqw: width / 100
    readonly property int clockPx: Math.max(1, Math.round(cqw * 3.9))
    readonly property int clockSecPx: Math.max(1, Math.round(cqw * 1.5))
    readonly property int datePx: Math.max(1, Math.round(cqw * 1.05))
    readonly property int userPx: Math.max(1, Math.round(cqw * 1.7))
    readonly property int userFieldPx: Math.max(1, Math.round(cqw * 1.05))
    readonly property int fieldPx: Math.max(1, Math.round(cqw * 0.95))
    readonly property int msgPx: Math.max(1, Math.round(cqw * 0.78))

    width: lockSurface ? lockSurface.width : 0
    height: lockSurface ? lockSurface.height : 0

    function refocus() {
        Qt.callLater(function() { authForm.focusFirst(); });
        authForm.restartFocusRetry();
    }

    Component.onCompleted: {
        if (primary && ready)
            refocus();
    }

    onVisibleChanged: {
        if (!visible)
            return;
        authForm.clearPassword();
        if (primary && ready)
            refocus();
    }

    onLockSerialChanged: {
        authForm.clearPassword();
        if (ready && primary)
            refocus();
    }

    onReadyChanged: {
        authForm.clearPassword();
        if (ready && primary)
            refocus();
    }

    LockBackdrop {
        anchors.fill: parent
        wallpaperSource: root.wallpaperSource
    }

    LockClock {
        anchors.fill: parent
        viaSuspend: root.viaSuspend
        batteryText: root.batteryText
        cqw: root.cqw
        clockPx: root.clockPx
        clockSecPx: root.clockSecPx
        datePx: root.datePx
        msgPx: root.msgPx
    }

    LockField {
        id: authForm
        cqw: root.cqw
        userText: root.userText
        userEditable: root.userEditable
        wrongPassword: root.wrongPassword
        authError: root.authError
        ready: root.ready
        primary: root.primary
        errorSerial: root.errorSerial
        userPx: root.userPx
        userFieldPx: root.userFieldPx
        fieldPx: root.fieldPx
        msgPx: root.msgPx

        onSubmitPassword: password => root.submitPassword(password)
        onSubmitCredentials: (username, password) => root.submitCredentials(username, password)
        onPasswordEdited: root.passwordEdited()
    }
}
