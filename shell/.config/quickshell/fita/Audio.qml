pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Volume and mute go through wpctl.
Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    property real volume: 0
    property bool muted: false
    property real inputVolume: 0
    property bool inputMuted: false

    // PipeWire/wpctl volume is unbounded above 1.0; clamp only the display.
    readonly property int percent: Math.max(0, Math.min(100, Math.round(volume * 100)))
    readonly property int inputPercent: Math.max(0, Math.min(100, Math.round(inputVolume * 100)))

    property var nodes: []

    readonly property var sinks: nodes.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var sources: nodes.filter(n => !n.isSink && !n.isStream && n.audio)

    function setVolume(v) {
        const value = Math.max(0, Math.min(1, v));
        volume = value;
        run(sinkSetter, ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", value.toFixed(3)]);
    }

    function setMuted(m) {
        muted = m;
        run(sinkMuter, ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", m ? "1" : "0"]);
    }

    function setInputVolume(v) {
        const value = Math.max(0, Math.min(1, v));
        inputVolume = value;
        run(sourceSetter, ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", value.toFixed(3)]);
    }

    function setDefaultSink(node) {
        if (node)
            run(defaulter, ["wpctl", "set-default", "" + node.id]);
    }

    function run(process, command) {
        process.command = command;
        process.running = true;
    }

    function parse(text, isSink) {
        const match = /Volume:\s*([0-9.]+)/.exec(text);
        const value = match ? parseFloat(match[1]) : 0;
        const muted = text.indexOf("[MUTED]") !== -1;
        if (isSink) {
            root.volume = value;
            root.muted = muted;
        } else {
            root.inputVolume = value;
            root.inputMuted = muted;
        }
    }

    function poll() {
        run(sinkReader, ["wpctl", "get-volume", "@DEFAULT_AUDIO_SINK@"]);
        run(sourceReader, ["wpctl", "get-volume", "@DEFAULT_AUDIO_SOURCE@"]);
    }

    function label(node) {
        if (!node)
            return "—";
        return node.description || node.nickname || node.name;
    }

    function isBluetooth(node) {
        if (!node || !node.properties)
            return false;
        const props = node.properties;
        return props["device.api"] === "bluez5" || props["api.bluez5.profile"] !== undefined;
    }

    Process {
        id: sinkReader
        stdout: StdioCollector {
            onStreamFinished: root.parse(this.text, true)
        }
    }

    Process {
        id: sourceReader
        stdout: StdioCollector {
            onStreamFinished: root.parse(this.text, false)
        }
    }

    Process {
        id: sinkSetter
        onExited: root.poll()
    }

    Process {
        id: sinkMuter
        onExited: root.poll()
    }

    Process {
        id: sourceSetter
        onExited: root.poll()
    }

    Process {
        id: defaulter
        onExited: root.poll()
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.poll()
    }

    Component.onCompleted: root.poll()

    Instantiator {
        model: Pipewire.nodes

        delegate: QtObject {
            required property var modelData

            Component.onCompleted: root.nodes = root.nodes.concat([modelData])
            Component.onDestruction: root.nodes = root.nodes.filter(n => n !== modelData)
        }
    }
}
