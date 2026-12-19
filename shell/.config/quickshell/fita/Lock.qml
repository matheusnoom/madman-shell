pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Wayland._IdleNotify
import Quickshell.Services.Pam

// Stay locked on any failure: PAM and suspend only run when secure is true.
Singleton {
    id: root

    // wrongPassword is only bad/empty password; pamError is PAM infrastructure failure.
    property bool wrongPassword: false
    property bool pamError: false
    property bool viaSuspend: false
    property int errorSerial: 0
    property int lockSerial: 0

    // Idle seconds before auto lock+suspend; edit here, 0 disables.
    property int idleTimeoutSec: 2700

    readonly property string user: Quickshell.env("USER")
    readonly property bool secure: sessionLock.secure

    property bool pendingSuspend: false
    property string pendingPassword: ""
    property bool submitting: false

    function lock() {
        begin(false);
    }

    function lockAndSuspend() {
        begin(true);
    }

    function begin(suspend) {
        ShellState.close();
        lockSerial += 1;
        viaSuspend = suspend;
        pendingSuspend = suspend;
        wrongPassword = false;
        pamError = false;
        pendingPassword = "";
        submitting = false;
        suspendDelay.stop();
        if (pam.active)
            pam.abort();
        if (suspend)
            secureTimeout.restart();
        else
            secureTimeout.stop();
        Wallpaper.refreshQuery();
        sessionLock.locked = true;
        if (sessionLock.secure)
            onSecureStateChanged();
    }

    function clearError() {
        if (wrongPassword)
            wrongPassword = false;
        if (pamError)
            pamError = false;
    }

    // Editing the field cancels any stored password. Without this, a late
    // PAM prompt would submit the old password instead of the typed one.
    function onPasswordEdited() {
        // Cancel only the stored password. Error flags stay set so the
        // message and shake remain visible while the next attempt is typed;
        // auth() clears them when the next attempt actually starts.
        pendingPassword = "";
        pendingRetry.stop();
    }

    function unlockLock() {
        if (typeof sessionLock.unlock === "function") {
            sessionLock.unlock();
        } else {
            sessionLock.locked = false;
        }
    }

    // No logging here: PAM messages and password data must not reach logs.
    function failWrong(_reason) {
        wrongPassword = true;
        errorSerial += 1;
    }

    function failPam(_reason) {
        pamError = true;
    }

    function startPam() {
        if (!sessionLock.secure || pam.active) {
            return;
        }
        submitting = false;
        pam.config = "quickshell";
        pam.user = user;
        if (!pam.start()) {
            failPam("PAM did not start");
            return;
        }
        maybeRespond();
    }

    function auth(password) {
        if (password === "") {
            failWrong("empty password");
            return;
        }
        if (!sessionLock.secure) {
            return;
        }
        if (submitting) {
            return;
        }
        clearError();
        if (pam.active) {
            if (pam.responseRequired) {
                submitting = true;
                pam.respond(password);
            } else {
                pendingPassword = password;
                maybeRespond();
                pendingRetry.restart();
            }
            return;
        }
        // PAM session ended (e.g. previous attempt failed): reopen.
        pendingPassword = password;
        maybeRespond();
        startPam();
    }

    function maybeRespond() {
        if (!pam.active || !pam.responseRequired || submitting) {
            return;
        }
        if (pendingPassword === "") {
            return;
        }
        const password = pendingPassword;
        pendingPassword = "";
        submitting = true;
        pam.respond(password);
    }

    function onSecureStateChanged() {
        if (sessionLock.secure) {
            secureTimeout.stop();
            startPam();
            if (pendingSuspend)
                suspendDelay.restart();
            return;
        }
        suspendDelay.stop();
        if (pendingSuspend) {
            pendingSuspend = false;
            console.warn("fita/lock: suspend aborted — lock is not secure");
        }
    }

    WlSessionLock {
        id: sessionLock
        locked: false

        onLockStateChanged: {
            if (locked)
                return;
            secureTimeout.stop();
            suspendDelay.stop();
            root.pendingSuspend = false;
            root.viaSuspend = false;
            root.wrongPassword = false;
            root.pamError = false;
            root.pendingPassword = "";
            root.submitting = false;
            if (pam.active)
                pam.abort();
        }

        onSecureStateChanged: root.onSecureStateChanged()

        surface: Component {
            WlSessionLockSurface {
                id: sessionSurface
                color: Tokens.cVoid

                LockSurface {
                    lockSurface: sessionSurface
                    userText: root.user
                    wrongPassword: root.wrongPassword
                    authError: root.pamError
                    ready: root.secure
                    viaSuspend: root.viaSuspend
                    wallpaperSource: Wallpaper.currentPath
                    batteryText: Battery.present ? ("BATERIA " + Battery.percent + "%") : ""
                    lockSerial: root.lockSerial
                    errorSerial: root.errorSerial

                    onSubmitPassword: password => root.auth(password)
                    onPasswordEdited: root.onPasswordEdited()
                }
            }
        }
    }

    PamContext {
        id: pam
        config: "quickshell"

        onResponseRequiredChanged: {
            if (!responseRequired)
                return;
            submitting = false;
            root.maybeRespond();
        }

        onPamMessage: {
            if (responseRequired) {
                submitting = false;
                root.maybeRespond();
            }
            if (pendingPassword !== "")
                pendingRetry.restart();
        }

        onCompleted: result => {
            submitting = false;
            pendingPassword = "";
            if (result === PamResult.Success) {
                wrongPassword = false;
                pamError = false;
                if (sessionLock.locked)
                    unlockLock();
                return;
            }
            if (result === PamResult.Failed) {
                root.failWrong("PAM result Failed");
                // Do not restart PAM here: a PAM that fails without a prompt
                // would loop. auth() starts a fresh PAM on the next submit.
                return;
            }
            // Error / MaxTries: PAM infrastructure failure; no auto-restart.
            root.failPam("PAM result " + result);
            if (result === PamResult.MaxTries && pam.active)
                pam.abort();
        }

        onError: error => {
            submitting = false;
            pendingPassword = "";
            // Stay locked; do not restart PAM in a loop.
            root.failPam("PAM error " + error);
        }
    }

    // Short recheck while a pending password is stored (e.g. submit before prompt or missed signal).
    Timer {
        id: pendingRetry
        interval: 150
        repeat: true
        running: pendingPassword !== "" && !submitting
        onTriggered: {
            if (pendingPassword === "")
                return;
            if (!sessionLock.secure || pamError) {
                pendingPassword = "";
                return;
            }
            if (pam.active) {
                if (pam.responseRequired) {
                    submitting = false;
                    root.maybeRespond();
                } else {
                    root.maybeRespond();
                }
            } else {
                root.startPam();
            }
        }
    }

    IdleMonitor {
        enabled: root.idleTimeoutSec > 0
        timeout: root.idleTimeoutSec
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle)
                root.lockAndSuspend();
        }
    }

    // Wait 350 ms after secure so lock paints before suspend (avoids flash); only suspend if still locked && secure.
    Timer {
        id: suspendDelay
        interval: 350
        repeat: false
        onTriggered: {
            if (!pendingSuspend)
                return;
            pendingSuspend = false;
            if (sessionLock.locked && sessionLock.secure) {
                Quickshell.execDetached(["systemctl", "suspend"]);
            } else {
                console.warn("fita/lock: suspend aborted — lock is not secure");
            }
        }
    }

    Timer {
        id: secureTimeout
        interval: 3000
        repeat: false
        onTriggered: {
            if (!pendingSuspend)
                return;
            pendingSuspend = false;
            console.warn("fita/lock: suspend aborted — lock did not confirm secure");
        }
    }
}
