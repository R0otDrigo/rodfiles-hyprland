pragma Singleton
import QtQuick
import Quickshell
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
