import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.components

// Escritorios: píldora que se desliza y se estira hacia el activo
Item {
    id: root
    readonly property int active: Hyprland.focusedWorkspace?.id ?? 1
    readonly property var ids: Hyprland.workspaces.values.map(w => w.id).filter(id => id > 0)
    readonly property int count: Math.max(5, active, ...ids)
    readonly property int dot: 22

    implicitWidth: row.implicitWidth
    implicitHeight: dot

    function go(id) { Hyprland.dispatch(`hl.dsp.focus({ workspace = ${id} })`) }

    // Indicador: el borde delantero va rápido y el trasero lento -> efecto "estirar"
    Rectangle {
        id: indicator
        readonly property Item target: rep.count >= root.active ? rep.itemAt(root.active - 1) : null
        readonly property real targetX: target ? target.x : 0
        readonly property real targetW: target ? target.width : root.dot
        property real edgeL: targetX
        property real edgeR: targetX + targetW
        Behavior on edgeL { Anim { duration: indicator.targetX < indicator.x ? Theme.normal * 0.7 : Theme.normal * 1.4 } }
        Behavior on edgeR { Anim { duration: indicator.targetX > indicator.x ? Theme.normal * 0.7 : Theme.normal * 1.4 } }
        x: edgeL
        width: edgeR - edgeL
        height: root.dot
        radius: height / 2
        color: Theme.accent
    }

    Row {
        id: row
        spacing: 4
        Repeater {
            id: rep
            model: root.count
            delegate: MouseArea {
                id: ws
                required property int index
                readonly property int wsId: index + 1
                readonly property bool isActive: wsId === root.active
                readonly property bool occupied: root.ids.includes(wsId)

                width: isActive ? root.dot * 1.9 : root.dot
                height: root.dot
                Behavior on width { Anim { easing.bezierCurve: Theme.expressive; duration: Theme.slow } }
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.go(wsId)

                Rectangle {
                    anchors.centerIn: parent
                    width: ws.isActive ? 6 : ws.containsMouse ? 10 : ws.occupied ? 8 : 5
                    height: width
                    radius: width / 2
                    color: ws.isActive ? Theme.crust : ws.occupied ? Theme.text : Theme.overlay
                    Behavior on width { Anim { duration: Theme.fast } }
                    Behavior on color { CAnim {} }
                }
            }
        }
    }

    WheelHandler {
        onWheel: e => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${e.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
