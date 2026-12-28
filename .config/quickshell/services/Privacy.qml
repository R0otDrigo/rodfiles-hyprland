pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

// Qué apps están usando el micrófono o la cámara ahora mismo.
// Micrófono: flujos de captura de PipeWire (sin contar los medidores de nivel).
// Cámara: procesos con /dev/video* abierto (Discord, Firefox y la mayoría usan V4L2 directo).
Singleton {
    id: root

    readonly property var micStreams: Pipewire.nodes.values.filter(n =>
        n.isStream && (n.type & PwNodeType.AudioInStream) === PwNodeType.AudioInStream)
    PwObjectTracker { objects: root.micStreams }

    readonly property var micApps: uniq(micStreams
        .filter(n => n.properties["stream.monitor"] !== "true")
        .map(n => n.properties["application.name"] || n.name || "?"))
    property var camApps: []

    readonly property bool mic: micApps.length > 0
    readonly property bool cam: camApps.length > 0

    function uniq(a) { return [...new Set(a)] }

    Process {
        id: camProc
        command: ["sh", "-c",
            "find /proc/[0-9]*/fd -maxdepth 1 -lname '/dev/video*' 2>/dev/null | cut -d/ -f3 | sort -u | xargs -r -I{} cat /proc/{}/comm"]
        stdout: StdioCollector {
            onStreamFinished: root.camApps = root.uniq(text.split("\n").filter(s => s && s !== "wireplumber"))
        }
    }
    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!camProc.running) camProc.running = true
    }
}
