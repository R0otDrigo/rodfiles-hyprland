import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services
import qs.components

// Selector de fondos: ←/→ elegir, Enter aplicar, Esc cerrar
ColumnLayout {
    id: root
    spacing: 12
    property bool active: false

    onActiveChanged: {
        if (active) {
            // Empezar en el fondo actual
            for (let i = 0; i < Wallpaper.count; i++)
                if (Wallpaper.model.get(i, "filePath") === Wallpaper.current) { list.currentIndex = i; break }
            list.positionViewAtIndex(list.currentIndex, ListView.Center)
            Qt.callLater(() => keys.forceActiveFocus())
        }
    }

    function apply(i) {
        const path = Wallpaper.model.get(i, "filePath")
        if (path) Wallpaper.set(path)
    }

    Item {
        id: keys
        focus: true
        Keys.onLeftPressed: list.decrementCurrentIndex()
        Keys.onRightPressed: list.incrementCurrentIndex()
        Keys.onReturnPressed: root.apply(list.currentIndex)
        Keys.onEnterPressed: root.apply(list.currentIndex)
        Keys.onEscapePressed: Panels.closeAll()
    }

    RowLayout {
        Layout.fillWidth: true
        Icon { text: Icons.image; color: Theme.accent; font.pixelSize: 18 }
        StyledText {
            Layout.fillWidth: true
            text: "Fondos de pantalla"
            font.weight: Font.DemiBold
            font.pixelSize: 15
        }
        StyledText {
            text: Wallpaper.count + (Wallpaper.count === 1 ? " fondo" : " fondos")
            color: Theme.overlay
        }
        IconButton {
            text: Icons.folder
            onClicked: { Panels.closeAll(); Apps.openDir(Wallpaper.dir) }
        }
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: 132
        orientation: ListView.Horizontal
        spacing: 12
        clip: true
        model: Wallpaper.model
        highlightMoveDuration: Theme.normal
        highlightRangeMode: ListView.ApplyRange
        preferredHighlightBegin: width / 2 - 110
        preferredHighlightEnd: width / 2 + 110
        boundsBehavior: Flickable.StopAtBounds

        delegate: MouseArea {
            id: card
            required property int index
            required property string filePath
            required property string fileBaseName
            readonly property bool sel: ListView.isCurrentItem
            readonly property bool isCurrent: filePath === Wallpaper.current
            width: 208
            height: 132
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: { list.currentIndex = index; root.apply(index) }

            ClippingRectangle {
                anchors.fill: parent
                anchors.margins: card.sel ? 0 : 6
                radius: 18
                color: Theme.surface0
                Behavior on anchors.margins { Anim { duration: Theme.normal; easing.bezierCurve: Theme.expressive } }
                Image {
                    anchors.fill: parent
                    source: "file://" + card.filePath
                    sourceSize: Qt.size(416, 264)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }
            Rectangle {
                anchors.fill: parent
                anchors.margins: card.sel ? 0 : 6
                radius: 18
                color: "transparent"
                border.width: card.sel ? 3 : 0
                border.color: Theme.accent
                Behavior on anchors.margins { Anim { duration: Theme.normal; easing.bezierCurve: Theme.expressive } }
            }
            Rectangle {
                visible: card.isCurrent
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 12
                width: 24; height: 24; radius: 12
                color: Theme.accent
                Icon { anchors.centerIn: parent; text: Icons.check; color: Theme.onAccent; font.pixelSize: 14 }
            }
        }
    }

    StyledText {
        visible: Wallpaper.count === 0
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: "Pon imágenes en ~/Pictures/Wallpapers"
        color: Theme.overlay
    }
}
