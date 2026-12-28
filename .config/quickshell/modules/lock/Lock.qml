import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.services

// Bloqueo de sesión seguro (ext-session-lock): si el shell fallara,
// Hyprland mantiene la pantalla bloqueada.
Scope {
    id: root
    property string pending: ""
    property bool busy: false
    property string status: ""
    property int failures: 0

    function submit(password) {
        if (busy || !password) return
        status = ""
        busy = true
        pending = password
        pam.start()
    }

    PamContext {
        id: pam
        config: "login"

        onPamMessage: {
            if (responseRequired) {
                respond(root.pending)
                root.pending = ""
            } else if (messageIsError) {
                root.status = message
            }
        }
        onCompleted: result => {
            root.busy = false
            if (result === PamResult.Success) {
                root.failures = 0
                LockState.unlock()
            } else {
                root.status = "Contraseña incorrecta"
                root.failures++
            }
        }
        onError: err => {
            root.busy = false
            root.status = "Error de autenticación"
            root.failures++
        }
    }

    WlSessionLock {
        locked: LockState.locked

        WlSessionLockSurface {
            color: "black"
            LockSurface {
                anchors.fill: parent
                lock: root
            }
        }
    }
}
