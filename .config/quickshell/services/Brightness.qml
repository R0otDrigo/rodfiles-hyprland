pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Brillo de la pantalla OLED (intel_backlight; nvidia_0 no controla nada)
Singleton {
    id: root
    readonly property string device: "intel_backlight"
    property int max: 0
    property int raw: 0
    readonly property real value: max > 0 ? raw / max : 0

    FileView {
        id: maxFile
        path: `/sys/class/backlight/${root.device}/max_brightness`
        onLoaded: root.max = parseInt(text())
    }
    FileView {
        id: curFile
        path: `/sys/class/backlight/${root.device}/brightness`
        onLoaded: {
            const v = parseInt(text())
            if (!isNaN(v) && !pending.running) root.raw = v
        }
    }

    // sysfs no avisa de cambios: se relee cada pocos segundos
    Timer { interval: 3000; running: true; repeat: true; onTriggered: curFile.reload() }
    Timer { id: pending; interval: 600 }

    function set(v) {
        if (max <= 0) return
        v = Math.max(0.05, Math.min(1, v))   // nunca apagar del todo la OLED
        raw = Math.round(v * max)
        pending.restart()
        Quickshell.execDetached(["brightnessctl", "-q", "-d", device, "set", String(raw)])
        Panels.showOsd("brightness")
    }
}
