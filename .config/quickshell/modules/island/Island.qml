import QtQuick
import qs.config
import qs.services
import qs.components

// Isla dinámica: cambia de forma según lo que haya que mostrar
Rectangle {
    id: root
    readonly property var popup: Notifs.popups.length > 0 ? Notifs.popups[0] : null
    readonly property string mode: Panels.wallpaper ? "wallpaper"
                                 : Panels.power ? "power"
                                 : Panels.launcher ? "launcher"
                                 : popup ? "notif"
                                 : Panels.osdVisible ? "osd"
                                 : Panels.dashboard ? "dash"
                                 : (hover.hovered && Media.player) ? "media"
                                 : "idle"

    readonly property real targetWidth: {
        switch (mode) {
        case "wallpaper": return 760
        case "power": return 660
        case "launcher": return 600
        case "notif": return 440
        case "osd":   return 340
        case "dash":  return 720
        case "media": return 420
        default:      return idle.implicitWidth + 36
        }
    }
    readonly property real targetHeight: {
        switch (mode) {
        case "wallpaper": return wall.implicitHeight + 36
        case "power": return power.implicitHeight + 36
        case "launcher": return launcher.implicitHeight + 28
        case "notif": return notif.implicitHeight + 28
        case "dash":  return dash.implicitHeight + 36
        case "media": return 72
        default:      return Theme.barHeight
        }
    }

    width: targetWidth
    height: targetHeight
    radius: mode === "idle" || mode === "osd" ? height / 2 : 28
    color: Theme.island
    border.width: 1
    border.color: Theme.border
    clip: true

    Behavior on width  { Anim { duration: Theme.slow; easing.bezierCurve: Theme.expressive } }
    Behavior on height { Anim { duration: Theme.slow; easing.bezierCurve: Theme.expressive } }
    Behavior on radius { Anim { duration: Theme.normal } }

    HoverHandler { id: hover }

    // Clic en el reloj -> panel con calendario y música
    TapHandler {
        enabled: root.mode === "idle" || root.mode === "media"
        onTapped: { Panels.controlCenter = false; Panels.dashboard = true }
    }

    // Tiempo de vida de la notificación visible (se pausa con el ratón encima)
    Timer {
        id: popTimer
        interval: root.popup ? root.popup.timeout : 5000
        running: !!root.popup && !hover.hovered
        onTriggered: if (root.popup) Notifs.drop(root.popup.uid)
    }
    onPopupChanged: popTimer.restart()

    // Cada vista aparece con fundido + escala
    component View: Item {
        required property string name
        readonly property bool shown: root.mode === name
        opacity: shown ? 1 : 0
        scale: shown ? 1 : 0.92
        visible: opacity > 0.01
        Behavior on opacity { Anim { duration: shown ? Theme.normal : Theme.fast } }
        Behavior on scale { Anim { duration: Theme.slow; easing.bezierCurve: Theme.expressive } }
    }

    View {
        name: "idle"
        anchors.centerIn: parent
        width: idle.implicitWidth; height: Theme.barHeight
        IdleView { id: idle }
    }

    View {
        name: "osd"
        anchors.centerIn: parent
        width: 340 - 36; height: Theme.barHeight
        OsdView { anchors.fill: parent }
    }

    View {
        name: "media"
        anchors.centerIn: parent
        width: 420 - 28; height: 72 - 20
        MediaView { anchors.fill: parent; compact: true }
    }

    View {
        name: "notif"
        x: 14; y: 14
        width: 440 - 28; height: notif.implicitHeight
        NotifView { id: notif; width: parent.width; entry: root.popup }
    }

    View {
        name: "wallpaper"
        x: 18; y: 18
        width: 760 - 36; height: wall.implicitHeight
        WallpaperView { id: wall; width: parent.width; active: Panels.wallpaper }
    }

    View {
        name: "power"
        x: 18; y: 18
        width: 660 - 36; height: power.implicitHeight
        PowerView { id: power; width: parent.width; active: Panels.power }
    }

    View {
        name: "launcher"
        x: 14; y: 14
        width: 600 - 28; height: launcher.implicitHeight
        LauncherView { id: launcher; width: parent.width; active: Panels.launcher }
    }

    View {
        name: "dash"
        x: 18; y: 18
        width: 720 - 36; height: dash.implicitHeight
        DashView { id: dash; width: parent.width }
    }
}
