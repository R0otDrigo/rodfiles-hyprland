import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Indicador de volumen / micrófono / brillo
RowLayout {
    id: root
    spacing: 12

    readonly property string kind: Panels.osdKind
    readonly property real value: kind === "brightness" ? Brightness.value
                                : kind === "mic" ? Audio.micVolume : Audio.volume
    readonly property bool muted: kind === "volume" ? Audio.muted : kind === "mic" ? Audio.micMuted : false
    readonly property string icon: kind === "brightness" ? Icons.brightness(value)
                                 : kind === "mic" ? (muted ? Icons.micOff : Icons.mic)
                                 : Icons.volume(value, muted)
    readonly property color tint: muted ? Theme.overlay : kind === "brightness" ? Theme.yellow : Theme.accent

    Icon {
        text: root.icon
        color: root.tint
        font.pixelSize: 18
        Layout.preferredWidth: 22
    }

    Rectangle {
        Layout.fillWidth: true
        height: 6
        radius: 3
        color: Theme.surface0
        Rectangle {
            height: parent.height
            radius: 3
            color: root.tint
            width: parent.width * Math.max(0, Math.min(1, root.muted ? 0 : root.value))
            Behavior on width { Anim { duration: Theme.fast } }
            Behavior on color { CAnim {} }
        }
    }

    StyledText {
        text: root.muted ? "mudo" : Math.round(root.value * 100) + "%"
        color: Theme.subtext
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: 38
    }
}
