pragma Singleton
import QtQuick
import Quickshell

// Estado compartido: paneles abiertos y OSD de la isla
Singleton {
    id: root
    property bool controlCenter: false
    property bool dashboard: false
    property bool launcher: false
    property bool power: false
    property bool wallpaper: false
    readonly property bool wantsKeyboard: launcher || power || wallpaper
    // El "clic fuera" del launcher se arma un instante después de abrir
    property bool launcherGrab: false
    onWantsKeyboardChanged: { launcherGrab = false; if (wantsKeyboard) grabDelay.restart() }
    Timer { id: grabDelay; interval: 250; onTriggered: root.launcherGrab = root.wantsKeyboard }

    function toggleWallpaper() {
        const open = !wallpaper
        closeAll()
        wallpaper = open
    }

    function togglePower() {
        const open = !power
        closeAll()
        power = open
    }

    function toggleLauncher() {
        const open = !launcher
        closeAll()
        launcher = open
    }

    property string osdKind: ""      // "volume" | "mic" | "brightness"
    property bool osdVisible: false
    property bool ready: false       // evita OSD falsos al arrancar

    function showOsd(kind) {
        if (!ready) return
        osdKind = kind
        osdVisible = true
        osdTimer.restart()
    }

    function closeAll() {
        controlCenter = false
        dashboard = false
        launcher = false
        power = false
        wallpaper = false
    }

    Timer { id: osdTimer; interval: 1600; onTriggered: root.osdVisible = false }
    Timer { interval: 2500; running: true; onTriggered: root.ready = true }
}
