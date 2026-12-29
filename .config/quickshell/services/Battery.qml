pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

// Batería + avisos al 20 %, 10 % y 5 %
Singleton {
    id: root
    readonly property var dev: UPower.displayDevice
    readonly property bool available: !!dev && dev.isLaptopBattery
    readonly property real level: {
        const p = dev ? dev.percentage : 0
        return p > 1 ? p / 100 : p
    }
    readonly property int percent: Math.round(level * 100)
    readonly property bool charging: !!dev && (dev.state === UPowerDeviceState.Charging
                                            || dev.state === UPowerDeviceState.PendingCharge)
    readonly property bool full: !!dev && dev.state === UPowerDeviceState.FullyCharged
    readonly property bool onAc: !UPower.onBattery
    readonly property real watts: dev ? Math.abs(dev.changeRate) : 0

    readonly property string profile: PowerProfiles.profile === PowerProfile.Performance ? "performance"
                                    : PowerProfiles.profile === PowerProfile.PowerSaver ? "power-saver"
                                    : "balanced"

    function cycleProfile() {
        if (PowerProfiles.profile === PowerProfile.PowerSaver) PowerProfiles.profile = PowerProfile.Balanced
        else if (PowerProfiles.profile === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile)
            PowerProfiles.profile = PowerProfile.Performance
        else PowerProfiles.profile = PowerProfile.PowerSaver
    }

    function profileName(p) {
        return p === "performance" ? "Rendimiento" : p === "power-saver" ? "Ahorro" : "Equilibrado"
    }

    function fmtTime(secs) {
        if (!secs || secs <= 0) return ""
        const h = Math.floor(secs / 3600)
        const m = Math.round((secs % 3600) / 60)
        return h > 0 ? `${h} h ${String(m).padStart(2, "0")} min` : `${m} min`
    }

    readonly property string status: {
        if (!available) return ""
        if (full) return "Cargada"
        if (charging) {
            const t = fmtTime(dev.timeToFull)
            return t ? `Cargando · llena en ${t}` : "Cargando"
        }
        if (onAc) return "Conectada"
        const t = fmtTime(dev.timeToEmpty)
        return t ? `${t} restantes` : "Descargando"
    }

    // ---- Modo de carga (Lenovo: Long_Life = conservación ~80 %) ----
    // Se escribe sin sudo gracias a /etc/udev/rules.d/90-battery-charge.rules
    readonly property string chargePath: "/sys/class/power_supply/BAT0/charge_types"
    property string chargeMode: ""          // "Long_Life" | "Standard" | "Fast"
    property var chargeModes: []
    readonly property bool conserving: chargeMode === "Long_Life"

    function chargeName(m) {
        return m === "Long_Life" ? "Conservar (80 %)" : m === "Fast" ? "Carga rápida" : m === "Standard" ? "Normal" : "—"
    }
    function cycleCharge() {
        const order = ["Long_Life", "Standard", "Fast"].filter(m => chargeModes.includes(m))
        if (!order.length) return
        setCharge(order[(order.indexOf(chargeMode) + 1) % order.length])
    }
    function setCharge(m) {
        if (["Long_Life", "Standard", "Fast"].indexOf(m) < 0) return
        // El modo va como argumento, nunca dentro del texto del comando
        writer.command = ["sh", "-c", 'printf "%s" "$1" > "$2"', "sh", m, chargePath]
        writer.running = true
    }

    FileView {
        id: chargeFile
        path: root.chargePath
        onLoaded: {
            const t = text().trim()
            root.chargeModes = t.replace(/[\[\]]/g, "").split(/\s+/)
            root.chargeMode = (t.match(/\[(\w+)\]/) || [])[1] || ""
        }
    }
    Process {
        id: writer
        onExited: (code) => {
            chargeFile.reload()
            if (code !== 0) Notifs.alert("Modo de carga", "Sin permiso para cambiarlo: falta la regla udev.", false)
        }
    }

    // ---- Avisos ----
    property int last: 101
    function check() {
        if (!available) return
        if (onAc || charging) { last = 101; return }
        const thresholds = [
            { at: 5,  title: "Batería al %1%", body: "Conecta el cargador YA: el portátil se apagará al 2 %.", crit: true },
            { at: 10, title: "Batería al %1%", body: "Conecta el cargador pronto.", crit: true },
            { at: 20, title: "Batería baja: %1%", body: "Ve pensando en conectar el cargador.", crit: false }
        ]
        for (const t of thresholds) {
            if (percent <= t.at && last > t.at) {
                Notifs.alert(t.title.arg(percent), t.body, t.crit)
                break
            }
        }
        last = percent
    }
    onPercentChanged: check()
    onOnAcChanged: check()
    Timer { interval: 4000; running: true; onTriggered: root.check() }
}
