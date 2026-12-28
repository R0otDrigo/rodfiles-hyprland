import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Aviso estático de micrófono (verde) y cámara (rojo) en uso.
// Al pasar el ratón muestra qué apps los usan.
Rectangle {
    id: root
    readonly property string apps: [...new Set([...Privacy.micApps, ...Privacy.camApps])].join(", ")

    visible: Privacy.mic || Privacy.cam
    implicitHeight: 24
    implicitWidth: row.implicitWidth + 14
    radius: height / 2
    color: Theme.surface0

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 6
        StyledText { visible: Privacy.mic; text: Icons.mic; color: Theme.green; font.pixelSize: 14 }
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
