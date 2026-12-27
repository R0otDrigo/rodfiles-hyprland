pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false

    PwObjectTracker { objects: [root.sink, root.source] }

    function clamp(v) { return Math.max(0, Math.min(1, v)) }

    function setVolume(v) {
        if (!sink?.audio) return
        sink.audio.muted = false
        sink.audio.volume = clamp(v)
    }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !sink.audio.muted }

    function setMic(v) {
        if (!source?.audio) return
        source.audio.muted = false
        source.audio.volume = clamp(v)
    }
    function toggleMic() { if (source?.audio) source.audio.muted = !source.audio.muted }

    onVolumeChanged: Panels.showOsd("volume")
    onMutedChanged: Panels.showOsd("volume")
    onMicMutedChanged: Panels.showOsd("mic")
}
