pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Consumo de recursos. Mide cada 5 s en segundo plano (para el historial) y cada 1,5 s
// mientras el dashboard está abierto (active).
// La GPU NVIDIA se consulta solo si ya está despierta: leer su estado en sysfs no la despierta.
Singleton {
    id: root
    property bool active: false

    property real cpu: 0            // 0..1
    property real ram: 0            // 0..1
    property real ramUsedGb: 0
    property real ramTotalGb: 0
    property real cpuTemp: 0        // °C
    property real diskTemp: 0
    property real disk: 0           // 0..1
    property real diskUsedGb: 0
    property real diskTotalGb: 0
    property real netDown: 0        // bytes/s
    property real netUp: 0
    property real watts: 0
    property bool charging: false
    property bool gpuAwake: false
    property real gpu: 0            // 0..1 (solo si está despierta)
    property real gpuTemp: 0
    property real gpuWatts: 0
    property var cpuHistory: []     // últimos 40 valores (≈ 3 min en segundo plano)
    property var netHistory: []
    property var camApps: []        // procesos con /dev/video* abierto (lo usa Privacy)

    property var _prev: ({})
    onActiveChanged: if (active && !proc.running) proc.running = true
    readonly property int interval: active ? 1500 : 5000

    function fmtBytes(b) {
        if (b < 1024) return Math.round(b) + " B/s"
        if (b < 1048576) return (b / 1024).toFixed(b < 10240 ? 1 : 0) + " KB/s"
        return (b / 1048576).toFixed(1) + " MB/s"
    }

    function push(list, v) {
        const l = list.slice(-39); l.push(v); return l
    }

    function parse(text) {
        const kv = {}
        for (const line of text.split("\n")) {
            const i = line.indexOf("=")
            if (i > 0) kv[line.slice(0, i)] = line.slice(i + 1).trim()
        }
        const now = Date.now()
        const p = _prev

        // CPU: diferencia entre dos lecturas de /proc/stat
        if (kv.cpu) {
            const f = kv.cpu.split(/\s+/).map(Number)
            const idle = f[3] + f[4]
            const total = f.reduce((a, b) => a + b, 0)
            if (p.total !== undefined && total > p.total)
                cpu = Math.max(0, Math.min(1, 1 - (idle - p.idle) / (total - p.total)))
            p.idle = idle; p.total = total
        }
        if (kv.memtotal) {
            const t = Number(kv.memtotal), a = Number(kv.memavail)
            ram = (t - a) / t
            ramUsedGb = (t - a) / 1048576
            ramTotalGb = t / 1048576
        }
        if (kv.cputemp) cpuTemp = Number(kv.cputemp) / 1000
        if (kv.nvmetemp) diskTemp = Number(kv.nvmetemp) / 1000
        if (kv.disk) {
            const d = kv.disk.split(/\s+/).map(Number)  // usado total (KB)
            diskUsedGb = d[0] / 1048576; diskTotalGb = d[1] / 1048576
            disk = d[1] > 0 ? d[0] / d[1] : 0
        }
        if (kv.rx) {
            const rx = Number(kv.rx), tx = Number(kv.tx)
            if (p.rx !== undefined && now > p.t) {
                const s = (now - p.t) / 1000
                netDown = Math.max(0, (rx - p.rx) / s)
                netUp = Math.max(0, (tx - p.tx) / s)
            }
            p.rx = rx; p.tx = tx
        }
        p.t = now
        if (kv.power) watts = Number(kv.power) / 1e6
        charging = kv.batstatus === "Charging" || kv.batstatus === "Full"
        gpuAwake = kv.gpustate === "active"
        if (gpuAwake && kv.gpu) {
            const g = kv.gpu.split(",").map(s => parseFloat(s))
            gpu = (g[0] || 0) / 100; gpuTemp = g[1] || 0; gpuWatts = g[2] || 0
        } else {
            gpu = 0; gpuWatts = 0
        }
        const cam = (kv.cam || "").split(",").filter(c => c && c !== "wireplumber")
        if (cam.join() !== camApps.join()) camApps = [...new Set(cam)]
        cpuHistory = push(cpuHistory, cpu)
        netHistory = push(netHistory, netDown)
    }

    // Un solo proceso corto por lectura; busca los sensores por nombre, no por número
    Process {
        id: proc
        command: ["sh", "-c", `
            echo "cpu=$(head -1 /proc/stat | cut -d' ' -f3-)"
            awk '/^MemTotal/{print "memtotal="$2} /^MemAvailable/{print "memavail="$2}' /proc/meminfo
            for z in /sys/class/thermal/thermal_zone*; do [ "$(cat $z/type)" = x86_pkg_temp ] && echo "cputemp=$(cat $z/temp)"; done
            for h in /sys/class/hwmon/hwmon*; do [ "$(cat $h/name)" = nvme ] && echo "nvmetemp=$(cat $h/temp1_input)"; done
            echo "disk=$(df -k --output=used,size / | tail -1)"
            dev=$(awk '$2=="00000000"{print $1; exit}' /proc/net/route)
            [ -n "$dev" ] && echo "rx=$(cat /sys/class/net/$dev/statistics/rx_bytes)" && echo "tx=$(cat /sys/class/net/$dev/statistics/tx_bytes)"
            for b in /sys/class/power_supply/BAT*; do
              echo "power=$(cat $b/power_now 2>/dev/null || echo 0)"; echo "batstatus=$(cat $b/status)"; break
            done
            echo "cam=$(find /proc/[0-9]*/fd -maxdepth 1 -lname '/dev/video*' 2>/dev/null | cut -d/ -f3 | sort -u | xargs -r -I{} cat /proc/{}/comm | tr '\\n' ',')"
            for d in /sys/bus/pci/devices/*; do
              [ "$(cat $d/vendor)" = 0x10de ] && [ "$(cat $d/class | cut -c1-6)" = 0x0300 ] || continue
              s=$(cat $d/power/runtime_status); echo "gpustate=$s"
              [ "$s" = active ] && command -v nvidia-smi >/dev/null && \
                echo "gpu=$(nvidia-smi --query-gpu=utilization.gpu,temperature.gpu,power.draw --format=csv,noheader,nounits)"
              break
            done
        `]
        stdout: StdioCollector { onStreamFinished: root.parse(text) }
    }

    Timer {
        interval: root.interval
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!proc.running) proc.running = true
    }
}
