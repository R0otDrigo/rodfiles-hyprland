import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Aviso de micrófono / cámara en uso. Al pasar el ratón muestra qué apps los usan.
Rectangle {
    id: root
    readonly property bool shown: Privacy.mic || Privacy.cam
    readonly property string apps: [...new Set([...Privacy.micApps, ...Privacy.camApps])].join(", ")

    visible: opacity > 0
    opacity: shown ? 1 : 0
    Behavior on opacity { Anim { duration: Theme.fast } }

    implicitHeight: 24
    implicitWidth: row.implicitWidth + 16
    Layout.preferredWidth: shown ? implicitWidth : 0
    Behavior on implicitWidth { Anim {} }
    radius: height / 2
    color: Qt.alpha(Theme.red, 0.16)
    clip: true

    // Latido suave para que se note sin molestar
    SequentialAnimation on border.width {
        running: root.shown
        loops: Animation.Infinite
        NumberAnimation { from: 0; to: 1.5; duration: 900; easing.type: Easing.InOutSine }
        NumberAnimation { from: 1.5; to: 0; duration: 900; easing.type: Easing.InOutSine }
    }
    border.color: Qt.alpha(Theme.red, 0.6)

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 5
        StyledText { visible: Privacy.mic; text: Icons.mic; color: Theme.red; font.pixelSize: 14 }
        StyledText { visible: Privacy.cam; text: Icons.camera; color: Theme.red; font.pixelSize: 14 }
        StyledText {
            visible: hover.containsMouse
            text: root.apps
            color: Theme.text
            font.pixelSize: Theme.fontSize - 1
        }
    }

    MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true }
}
