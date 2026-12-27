import QtQuick
import qs.config

// Deslizador grueso con icono dentro (volumen, micrófono, brillo)
Item {
    id: root
    property real value: 0
    property string icon: ""
    property color accent: Theme.accent
    property bool dimmed: false
    signal moved(real v)
    signal iconClicked()

    implicitHeight: 42

    function clamp(v) { return Math.max(0, Math.min(1, v)) }

    Rectangle {
        id: track
        anchors.fill: parent
        radius: height / 2
        color: Theme.surface0

        Rectangle {
            id: fill
            height: parent.height
            radius: height / 2
            color: root.dimmed ? Theme.surface2 : root.accent
            width: Math.max(height, parent.width * root.clamp(root.value))
            Behavior on width { enabled: !area.pressed; Anim {} }
            Behavior on color { CAnim {} }
        }
    }

    Icon {
        id: ic
        x: 13
        anchors.verticalCenter: parent.verticalCenter
        text: root.icon
        color: Theme.crust
        font.pixelSize: 17
    }

    StyledText {
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        text: Math.round(root.clamp(root.value) * 100) + "%"
        color: fill.width > parent.width - 62 ? Theme.crust : Theme.subtext
        font.pixelSize: 12
        font.weight: Font.DemiBold
    }

    MouseArea {
        id: area
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPressed: e => root.moved(root.clamp(e.x / width))
        onPositionChanged: e => { if (pressed) root.moved(root.clamp(e.x / width)) }
        onWheel: e => root.moved(root.clamp(root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05)))
    }

    MouseArea {
        x: 0; width: 40; height: parent.height
        cursorShape: Qt.PointingHandCursor
        onClicked: root.iconClicked()
    }
}
