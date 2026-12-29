pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Io

Singleton {
    id: root
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var devices: (adapter?.devices?.values ?? [])
        .filter(d => d.paired || d.connected || (adapter?.discovering && d.name))
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired))
    readonly property var connected: devices.filter(d => d.connected)

    function toggle() { if (adapter) adapter.enabled = !adapter.enabled }
    function scan(on) { if (adapter) adapter.discovering = on }
    function activate(d) {
        if (d.connected) d.disconnect()
        else if (!d.paired) pairNew(d)
        else d.connect()
    }

    // Emparejar necesita un "agente" que acepte la solicitud. Se arranca solo
    // mientras dura el emparejamiento (40 s) y luego se cierra: no gasta nada en reposo.
    property var pending: null
    function pairNew(d) {
        pending = d
        adapter.pairable = true
        agent.running = true
        startPair.restart()
    }
    Process {
        id: agent
        command: ["bluetoothctl", "--agent=NoInputNoOutput"]
        stdinEnabled: true      // mantiene viva la sesión de bluetoothctl
    }
    Timer {
        id: startPair
        interval: 800           // el agente tarda un instante en registrarse
        onTriggered: {
            if (!root.pending) return
            root.pending.trusted = true
            root.pending.pair()
            stopAgent.restart()
        }
    }
    // Al quedar emparejado: conectar (los auriculares no siempre lo hacen solos) y cerrar el agente
    Connections {
        target: root.pending
        function onPairedChanged() { if (root.pending?.paired) finish.restart() }
    }
    Timer {
        id: finish
        property int tries: 0
        interval: 3000
        repeat: true
        onTriggered: {
            const d = root.pending
            // El enlace del emparejamiento parece "conectado" un instante y luego se corta:
            // por eso siempre se intenta al menos una vez
            if (!d || (tries > 0 && d.connected) || tries >= 3) {
                tries = 0; stop()
                stopAgent.interval = 2000
                stopAgent.restart()
                return
            }
            tries++
            d.connect()
        }
    }
    // Cierra el agente al terminar, o a los 40 s si el emparejamiento no prospera
    Timer {
        id: stopAgent
        interval: 40000
        onTriggered: {
            agent.running = false
            if (root.adapter) root.adapter.pairable = false
            root.pending = null
            interval = 40000
        }
    }
}
