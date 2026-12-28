import QtQuick
import qs.config

// Botón redondo con icono, efecto hover y "pulsación"
MouseArea {
    id: root
    property alias text: label.text
    property color color: Theme.text
    property color hoverColor: Qt.rgba(1, 1, 1, 0.08)
    property color background: "transparent"
    property real size: 16

    implicitWidth: Math.max(implicitHeight, label.implicitWidth + 14)
    implicitHeight: 30
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.containsMouse ? root.hoverColor : root.background
        scale: root.pressed ? 0.9 : 1
        Behavior on color { CAnim { duration: Theme.fast } }
        Behavior on scale { Anim { duration: Theme.fast } }
    }

    Icon {
        id: label
        anchors.centerIn: parent
        color: root.color
        font.pixelSize: root.size
        scale: root.pressed ? 0.9 : 1
        Behavior on scale { Anim { duration: Theme.fast } }
    }
}
