import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.components

// Fondo de pantalla dibujado por Aurora, con fundido y ligero zoom al cambiar
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "black"
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "aurora-wallpaper"

    property bool showA: true
    readonly property string src: Wallpaper.current ? "file://" + Wallpaper.current : ""

    onSrcChanged: {
        const next = showA ? imgB : imgA
        next.source = src
        if (next.status === Image.Ready) swap()
    }

    function swap() {
        showA = !showA
    }

    component Wall: Image {
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        sourceSize: Qt.size(win.width * 1.25, win.height * 1.25)
        property bool shown: false
        opacity: shown ? 1 : 0
        scale: shown ? 1 : 1.05
        Behavior on opacity { Anim { duration: 900 } }
        Behavior on scale { Anim { duration: 1400 } }
    }

    Wall {
        id: imgA
        shown: win.showA && status === Image.Ready
        onStatusChanged: if (status === Image.Ready && !win.showA && source == win.src) win.swap()
    }
    Wall {
        id: imgB
        shown: !win.showA && status === Image.Ready
        onStatusChanged: if (status === Image.Ready && win.showA && source == win.src) win.swap()
    }

    Component.onCompleted: if (src) imgA.source = src
}
