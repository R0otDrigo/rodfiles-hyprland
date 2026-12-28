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

    // Indicador: posición calculada del layout final (no de los delegados mientras
    // animan), así nunca persigue un objetivo en movimiento. El borde delantero
    // va rápido y el trasero lento -> efecto "estirar".
    readonly property int gapW: 4
    readonly property real wideW: dot * 1.9
    property bool forward: true
    property int prev: 1
    Component.onCompleted: prev = active
    // Orden garantizado: primero la dirección, luego los bordes (que disparan las animaciones)
    function slotX(id) { return (id - 1) * (dot + gapW) }
    onActiveChanged: {
        forward = active > prev
        prev = active
        indicator.edgeL = slotX(active)
        indicator.edgeR = slotX(active) + wideW
    }

    Rectangle {
        id: indicator
        property real edgeL: 0
        property real edgeR: root.wideW
        Component.onCompleted: { edgeL = root.slotX(root.active); edgeR = edgeL + root.wideW }
        Behavior on edgeL { Anim { easing.bezierCurve: Theme.standard; duration: root.forward ? Theme.normal * 1.25 : Theme.normal * 0.7 } }
        Behavior on edgeR { Anim { easing.bezierCurve: Theme.standard; duration: root.forward ? Theme.normal * 0.7 : Theme.normal * 1.25 } }
        x: edgeL
        width: edgeR - edgeL
        height: root.dot
        radius: height / 2
        color: Theme.accent
    }

    Row {
        id: row
        spacing: root.gapW
        Repeater {
            id: rep
            model: root.count
            delegate: MouseArea {
                id: ws
                required property int index
                readonly property int wsId: index + 1
                readonly property bool isActive: wsId === root.active
                readonly property bool occupied: root.ids.includes(wsId)

                width: isActive ? root.wideW : root.dot
                height: root.dot
                Behavior on width { Anim { easing.bezierCurve: Theme.standard; duration: Theme.normal } }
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
