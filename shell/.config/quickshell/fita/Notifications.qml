pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications

Singleton {
    id: root

    // Entry schema: { id, app, summary, body, time, unread, urgent, actions } with actions = [{ identifier, text }].
    // Entries hold plain data only. Live Notification objects stay in
    // liveRefs, keyed by entry id, so the model never holds a dead object.
    property var entries: []
    readonly property var liveRefs: new Map()
    property var toast: null
    property int toastDuration: 5000

    // Stable entry id: use id, not object identity, which changes when an entry is copied.
    property int nextId: 1

    readonly property int unread: entries.filter(e => e.unread).length
    readonly property bool hasUrgent: entries.some(e => e.unread && e.urgent)
    readonly property string code: (unread < 10 ? "0" : "") + unread

    // Notifications may contain markup; the shell renders plain text.
    function plain(text) {
        if (!text)
            return "";
        return text
            .replace(/<br\s*\/?>/gi, "\n")
            .replace(/<[^>]*>/g, "")
            .replace(/&amp;/g, "&")
            .replace(/&lt;/g, "<")
            .replace(/&gt;/g, ">")
            .replace(/&quot;/g, "\"")
            .replace(/&#39;/g, "'")
            .trim();
    }

    function makeEntry(app, summary, body, urgent, actions) {
        return {
            id: root.nextId++,
            app: app,
            summary: summary || "",
            body: body || "",
            time: Clock.stamp,
            unread: true,
            urgent: urgent,
            actions: actions || []
        };
    }

    function push(notification) {
        // tracked keeps the object alive until dismiss/clear/prune below.
        notification.tracked = true;
        const entry = makeEntry(
            notification.appName || "Sistema",
            notification.summary,
            plain(notification.body),
            notification.urgency === NotificationUrgency.Critical,
            (notification.actions || []).filter(a => a.text && a.text.trim() !== "").map(a => ({ identifier: a.identifier, text: a.text }))
        );
        liveRefs.set(entry.id, notification);
        entries = [entry].concat(entries).slice(0, 50);
        pruneLive();
        if (!ShellState.dnd)
            showToast(entry, notification.expireTimeout);
    }

    // Message from the shell itself (no notification object behind it).
    function pushLocal(app, summary, body) {
        const entry = makeEntry(app, summary, body, false, []);
        entries = [entry].concat(entries).slice(0, 50);
        pruneLive();
        if (!ShellState.dnd)
            showToast(entry, 6000);
    }

    function showToast(entry, timeout) {
        toast = entry;
        toastDuration = timeout > 0 ? Math.min(timeout, 8000) : 5000;
        toastTimer.interval = toastDuration;
        toastTimer.restart();
    }

    function dismissToast() {
        toastTimer.stop();
        toast = null;
    }

    function markRead(entry) {
        const updated = Object.assign({}, entry, { unread: false });
        entries = entries.map(e => e.id === entry.id ? updated : e);
        if (toast && toast.id === entry.id)
            toast = updated;
    }

    function closeLive(id) {
        const notification = liveRefs.get(id);
        if (notification && typeof notification.dismiss === "function")
            notification.dismiss();
        liveRefs.delete(id);
    }

    function dismiss(entry) {
        entries = entries.filter(e => e.id !== entry.id);
        closeLive(entry.id);
        if (toast && toast.id === entry.id)
            dismissToast();
    }

    function clear() {
        entries = [];
        for (const id of Array.from(liveRefs.keys()))
            closeLive(id);
        dismissToast();
    }

    // Close the live object for an entry evicted from history (limit 50).
    function pruneLive() {
        const alive = new Set(entries.map(e => e.id));
        for (const id of Array.from(liveRefs.keys()))
            if (!alive.has(id))
                closeLive(id);
    }

    function invoke(entry, action) {
        const notification = liveRefs.get(entry.id);
        if (notification && notification.tracked && action) {
            const live = notification.actions.find(a => a.identifier === action.identifier);
            if (live)
                live.invoke();
        }
        markRead(entry);
    }

    NotificationServer {
        id: server
        keepOnReload: true
        actionsSupported: true
        bodySupported: true
        onNotification: notification => root.push(notification)
    }

    Timer {
        id: toastTimer
        onTriggered: root.toast = null
    }
}
