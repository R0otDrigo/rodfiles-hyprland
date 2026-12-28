import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Tarjeta del reproductor (compacta en la isla, grande en el panel)
RowLayout {
    id: root
    property bool compact: false
    spacing: 12

    Rectangle {
        Layout.preferredWidth: root.compact ? 52 : 84
        Layout.preferredHeight: Layout.preferredWidth
        radius: root.compact ? 14 : 20
        color: Theme.surface0
        clip: true
        Image {
            id: cover
            anchors.fill: parent
            source: Media.art
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            visible: status === Image.Ready
        }
        Icon {
            anchors.centerIn: parent
            visible: !cover.visible
            text: Icons.music
            color: Theme.accent
            font.pixelSize: root.compact ? 22 : 34
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2
        StyledText {
            Layout.fillWidth: true
            text: Media.player ? Media.title : "Nada sonando"
            font.weight: Font.DemiBold
            font.pixelSize: root.compact ? 13 : 15
            elide: Text.ElideRight
        }
        StyledText {
            Layout.fillWidth: true
            text: Media.player ? Media.artist : "Pon música en cualquier app"
            color: Theme.subtext
            elide: Text.ElideRight
        }
        RowLayout {
            visible: !root.compact && !!Media.player
            spacing: 4
            Layout.topMargin: 6
            IconButton { text: Icons.prev; onClicked: Media.prev() }
            IconButton {
                text: Media.playing ? Icons.pause : Icons.play
                background: Theme.accent
                hoverColor: Qt.lighter(Theme.accent, 1.1)
                color: Theme.crust
                size: 18
                implicitHeight: 36
                onClicked: Media.toggle()
            }
            IconButton { text: Icons.next; onClicked: Media.next() }
        }
    }

    RowLayout {
        visible: root.compact
        spacing: 2
        IconButton { text: Icons.prev; onClicked: Media.prev() }
        IconButton {
            text: Media.playing ? Icons.pause : Icons.play
            background: Theme.accent
            hoverColor: Qt.lighter(Theme.accent, 1.1)
            color: Theme.crust
            size: 18
            implicitHeight: 36
            onClicked: Media.toggle()
        }
        IconButton { text: Icons.next; onClicked: Media.next() }
    }
}
