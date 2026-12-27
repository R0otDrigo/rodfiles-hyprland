import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs.config
import qs.services
import qs.components
import qs.modules.island
import qs.modules.controlcenter

// Ventana de capa transparente que ocupa la pantalla; solo reciben clics
// las zonas visibles (máscara), así los paneles pueden crecer y animarse.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData

    anchors { top: true; left: true; right: true }
    implicitHeight: screen.height
    color: "transparent"
    exclusiveZone: Theme.barHeight + Theme.gap
    WlrLayershell.namespace: "aurora-bar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: Panels.wantsKeyboard ? WlrKeyboardFocus.Exclusive
                               : Panels.controlCenter ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        item: leftGroup
        Region { item: island }
        Region { item: rightGroup }
        Region { item: cc }
    }

    // Clic fuera de los paneles -> se cierran
    HyprlandFocusGrab {
        windows: [win]
        active: Panels.controlCenter || Panels.dashboard || Panels.launcherGrab
        onCleared: Panels.closeAll()
    }

    Shortcut {
        sequence: "Escape"
        enabled: Panels.controlCenter || Panels.dashboard || Panels.wantsKeyboard
        onActivated: Panels.closeAll()
    }

    // ---- Izquierda: logo + escritorios + ventana activa ----
    Rectangle {
        id: leftGroup
        x: Theme.margin
        y: Theme.gap
        height: Theme.barHeight
        width: leftRow.implicitWidth + 16
        radius: height / 2
        color: Theme.panel
        border.width: 1
        border.color: Theme.border
        Behavior on width { Anim {} }

        RowLayout {
            id: leftRow
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            IconButton {
                text: Icons.arch
                color: Theme.accent
                size: 17
                onClicked: Panels.toggleLauncher()
            }
            Workspaces {}
            StyledText {
                id: title
                readonly property string t: Hyprland.activeToplevel?.title ?? ""
                visible: t.length > 0
                text: t
                color: Theme.subtext
                elide: Text.ElideRight
                Layout.maximumWidth: Math.max(0, (win.width - island.width) / 2 - 260)
                Layout.rightMargin: 6
            }
        }
    }

    // ---- Centro: isla dinámica ----
    Island {
        id: island
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.gap
    }

    // ---- Derecha: bandeja + estado ----
    Rectangle {
        id: rightGroup
        anchors.right: parent.right
        anchors.rightMargin: Theme.margin
        y: Theme.gap
        height: Theme.barHeight
        width: rightRow.implicitWidth + 12
        radius: height / 2
        color: Theme.panel
        border.width: 1
        border.color: Theme.border
        Behavior on width { Anim {} }

        RowLayout {
            id: rightRow
            anchors.centerIn: parent
            spacing: 6

            Tray {}
            Status {}
            IconButton {
                text: Notifs.dnd ? Icons.bellOff : Notifs.count > 0 ? Icons.bellRing : Icons.bell
                color: Notifs.count > 0 && !Notifs.dnd ? Theme.accent : Theme.text
                onClicked: { Panels.dashboard = false; Panels.controlCenter = !Panels.controlCenter }

                Rectangle {
                    visible: Notifs.count > 0 && !Notifs.dnd
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.topMargin: 5
                    anchors.rightMargin: 6
                    width: 7; height: 7; radius: 3.5
                    color: Theme.red
                }
            }
        }
    }

    // ---- Centro de control ----
    ControlCenter {
        id: cc
        anchors.right: parent.right
        anchors.rightMargin: Theme.margin
        y: Theme.gap * 2 + Theme.barHeight
    }
}
