pragma Singleton
import QtQuick
import Quickshell

Singleton {
    id: root
    property bool locked: false      // la sesión está bloqueada (protocolo de Wayland)
    property bool unlocking: false   // animación de salida en curso

    function lock() {
        if (locked) return
        Panels.closeAll()
        unlocking = false
        locked = true
    }

    // Se llama cuando la contraseña es correcta: primero anima, luego desbloquea
    function unlock() {
        unlocking = true
        unlockTimer.restart()
    }

    Timer {
        id: unlockTimer
        interval: 450
        onTriggered: { root.locked = false; root.unlocking = false }
    }
}
