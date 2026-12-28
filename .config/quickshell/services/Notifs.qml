pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Servidor de notificaciones: emergentes en la isla + historial
Singleton {
    id: root
    property bool dnd: false
    property var popups: []
    property int seq: 0
    readonly property var history: server.trackedNotifications.values
    readonly property int count: history.length

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            n.tracked = true
            if (n.lastGeneration) return   // ya mostrada antes de recargar el shell
            const critical = n.urgency === NotificationUrgency.Critical
            if (root.dnd && !critical) return
            root.push({
                summary: n.summary,
                body: n.body,
                appName: n.appName,
                icon: n.image || n.appIcon,
                critical: critical,
                notif: n,
                timeout: critical ? 12000 : (n.expireTimeout > 0 ? Math.max(3000, n.expireTimeout) : 5500)
            })
        }
    }

    function push(e) {
        e.uid = ++seq
        popups = popups.concat([e])
    }
    function drop(uid) { popups = popups.filter(p => p.uid !== uid) }

    // Avisos internos del shell (batería, etc.)
    function alert(summary, body, critical) {
        push({ summary: summary, body: body, appName: "Sistema", icon: "",
               critical: critical, notif: null, timeout: critical ? 15000 : 8000 })
    }

    function clearAll() {
        for (const n of server.trackedNotifications.values.slice()) n.dismiss()
        popups = []
    }

    // Convierte nombre de icono / ruta / imagen en una URL usable
    function iconSource(icon) {
        if (!icon) return ""
        if (icon.startsWith("/")) return "file://" + icon
        if (icon.includes("://")) return icon
        return Quickshell.iconPath(icon, true)
    }
}
