pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// WiFi y cable vía NetworkManager (nmcli)
Singleton {
    id: root
    property bool wifiEnabled: true
    property bool ethernet: false
    property string ssid: ""
    property int signal: 0
    property var networks: []      // [{ ssid, signal, secure, active, known }]
    property var known: []
    property bool scanning: false
    property string connecting: ""
    property string error: ""

    readonly property bool connected: ssid.length > 0 || ethernet

    // Divide una línea de "nmcli -t" respetando los ":" escapados
    function fields(line) {
        const out = []
        let cur = ""
        for (let i = 0; i < line.length; i++) {
            const ch = line[i]
            if (ch === "\\" && i + 1 < line.length) { cur += line[++i]; continue }
            if (ch === ":") { out.push(cur); cur = ""; continue }
            cur += ch
        }
        out.push(cur)
        return out
    }

    function refresh() {
        devProc.running = true
        listProc.running = true
        radioProc.running = true
        knownProc.running = true
    }

    function rescan() {
        scanning = true
        Quickshell.execDetached(["nmcli", "device", "wifi", "rescan"])
        scanDone.restart()
    }

    function setWifi(on) {
        wifiEnabled = on
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"])
    }

    function connect(name, password) {
        error = ""
        connecting = name
        if (password)
            connectProc.command = ["nmcli", "device", "wifi", "connect", name, "password", password]
        else if (known.includes(name))
            connectProc.command = ["nmcli", "connection", "up", "id", name]
        else
            connectProc.command = ["nmcli", "device", "wifi", "connect", name]
        connectProc.running = true
    }

    function disconnect(name) {
        Quickshell.execDetached(["nmcli", "connection", "down", "id", name])
    }

    Process {
        id: devProc
        command: ["nmcli", "-t", "-f", "TYPE,STATE,CONNECTION", "device"]
        stdout: StdioCollector {
            onStreamFinished: {
                let eth = false
                for (const line of text.trim().split("\n")) {
                    const f = root.fields(line)
                    if (f[0] === "ethernet" && f[1] === "connected") eth = true
                }
                root.ethernet = eth
            }
        }
    }

    Process {
        id: listProc
        command: ["nmcli", "-t", "-f", "IN-USE,SIGNAL,SECURITY,SSID", "device", "wifi", "list", "--rescan", "no"]
        stdout: StdioCollector {
            onStreamFinished: {
                const map = {}
                let active = "", sig = 0
                for (const line of text.trim().split("\n")) {
                    if (!line) continue
                    const f = root.fields(line)
                    const name = f[3]
                    if (!name) continue
                    const s = parseInt(f[1]) || 0
                    const isActive = f[0] === "*"
                    if (isActive) { active = name; sig = s }
                    if (!map[name] || map[name].signal < s || isActive)
                        map[name] = { ssid: name, signal: s, secure: f[2].length > 0 && f[2] !== "--",
                                      active: isActive || (map[name]?.active ?? false) }
                }
                const list = Object.values(map)
                for (const n of list) n.known = root.known.includes(n.ssid)
                list.sort((a, b) => (b.active - a.active) || (b.signal - a.signal))
                root.networks = list
                root.ssid = active
                root.signal = sig
            }
        }
    }

    Process {
        id: radioProc
        command: ["nmcli", "radio", "wifi"]
        stdout: StdioCollector { onStreamFinished: root.wifiEnabled = text.trim() === "enabled" }
    }

    Process {
        id: knownProc
        command: ["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.known = text.trim().split("\n").map(l => root.fields(l))
                                  .filter(f => f[1] === "802-11-wireless").map(f => f[0])
            }
        }
    }

    Process {
        id: connectProc
        stderr: StdioCollector { id: connectErr }
        onExited: code => {
            if (code !== 0) root.error = connectErr.text.trim() || "No se pudo conectar"
            root.connecting = ""
            root.refresh()
        }
    }

    // Cambios en NetworkManager -> refrescar
    Process {
        running: true
        command: ["nmcli", "monitor"]
        stdout: SplitParser { onRead: _ => debounce.restart() }
    }

    Timer { id: debounce; interval: 500; onTriggered: root.refresh() }
    Timer { id: scanDone; interval: 3500; onTriggered: { root.scanning = false; root.refresh() } }
    Timer { interval: 20000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }
}
