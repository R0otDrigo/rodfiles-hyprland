pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

// Qué apps están usando el micrófono o la cámara ahora mismo.
// Micrófono: flujos de captura de PipeWire; llega por eventos, no consulta nada.
// Cámara: la mide Sysmon en su lectura de cada 5 s (sin proceso propio).
Singleton {
    id: root

    readonly property var micStreams: Pipewire.nodes.values.filter(n =>
        n.isStream && (n.type & PwNodeType.AudioInStream) === PwNodeType.AudioInStream)
    PwObjectTracker { objects: root.micStreams }

    readonly property var micApps: uniq(micStreams
        .filter(n => n.properties["stream.monitor"] !== "true")
        .map(n => n.properties["application.name"] || n.name || "?"))
    readonly property var camApps: Sysmon.camApps

    readonly property bool mic: micApps.length > 0
    readonly property bool cam: camApps.length > 0

    function uniq(a) {
        const seen = new Set()
        return a.filter(x => { const k = x.toLowerCase(); return seen.has(k) ? false : seen.add(k) })
    }
}
