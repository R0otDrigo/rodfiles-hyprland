import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.components

// Primer clic: se estira y pregunta. Segundo clic: ejecuta.
MouseArea {
    id: root
    property string icon
    property string label
    property var command: []
    property bool confirm: true
    property bool danger: false
    property bool armed: false

    implicitHeight: 34
    implicitWidth: armed ? text.implicitWidth + 48 : 34
    Behavior on implicitWidth { Anim { easing.bezierCurve: Theme.expressive; duration: Theme.slow } }
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: {
        if (!confirm || armed) {
            armed = false
            Panels.closeAll()
            Quickshell.execDetached(command)
        } else {
            armed = true
            disarm.restart()
        }
    }
    Timer { id: disarm; interval: 3000; onTriggered: root.armed = false }

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.armed ? (root.danger ? Theme.red : Theme.accent)
             : root.containsMouse ? Theme.surface1 : Theme.surface0
        Behavior on color { CAnim {} }
    }
    Row {
        anchors.centerIn: parent
        spacing: 6
        Icon {
            text: root.icon
            color: root.armed ? Theme.crust : (root.danger ? Theme.red : Theme.text)
        }
        StyledText {
            id: text
            visible: root.armed
            text: root.label
            color: Theme.crust
            font.weight: Font.DemiBold
        }
    }
}
