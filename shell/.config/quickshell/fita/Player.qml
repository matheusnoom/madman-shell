pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// MPRIS player; prefer an actively playing player over idle ones.
Singleton {
    id: root

    property var candidates: []

    readonly property var player: {
        let best = null;
        for (const p of candidates) {
            if (p.isPlaying)
                return p;
            if (!best)
                best = p;
        }
        return best;
    }

    readonly property bool available: player !== null
    readonly property bool playing: player ? player.isPlaying : false
    readonly property string title: player ? player.trackTitle : ""
    readonly property string artist: player ? player.trackArtist : ""
    readonly property string album: player ? player.trackAlbum : ""
    readonly property string artUrl: player ? player.trackArtUrl : ""
    readonly property real length: player ? player.length : 0
    readonly property bool canNext: player ? player.canGoNext : false
    readonly property bool canPrev: player ? player.canGoPrevious : false

    property real position: 0

    readonly property string elapsed: format(length > 0 ? Math.min(position, length) : position)
    readonly property string total: length > 0 ? format(length) : "--:--"
    readonly property real progress: length > 0 ? Math.max(0, Math.min(1, position / length)) : 0

    function format(sec) {
        const s = Math.max(0, Math.floor(sec));
        const m = Math.floor(s / 60);
        const r = s % 60;
        return m + ":" + (r < 10 ? "0" + r : r);
    }

    function toggle() {
        if (player)
            player.togglePlaying();
    }

    function next() {
        if (player && player.canGoNext)
            player.next();
    }

    function previous() {
        if (player && player.canGoPrevious)
            player.previous();
    }

    function seek(fraction) {
        if (player && player.canSeek && length > 0)
            player.position = Math.max(0, Math.min(1, fraction)) * length;
    }

    function sync() {
        position = player ? player.position : 0;
    }

    onPlayerChanged: sync()

    Timer {
        interval: 1000
        repeat: true
        running: root.player !== null
        onTriggered: root.sync()
    }

    Instantiator {
        model: Mpris.players

        delegate: QtObject {
            required property var modelData

            Component.onCompleted: root.candidates = root.candidates.concat([modelData])
            Component.onDestruction: root.candidates = root.candidates.filter(p => p !== modelData)
        }
    }
}
