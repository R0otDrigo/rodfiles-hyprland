import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services
import qs.components

// Historial de notificaciones
ColumnLayout {
    id: root
    spacing: 6
    readonly property var items: Notifs.history.slice().reverse()

    RowLayout {
        Layout.fillWidth: true
        StyledText {
            Layout.fillWidth: true
            text: Notifs.count > 0 ? `Notificaciones (${Notifs.count})` : "Notificaciones"
            color: Theme.subtext
            font.weight: Font.DemiBold
        }
        MouseArea {
            visible: Notifs.count > 0
            implicitWidth: clear.implicitWidth + 20
            implicitHeight: 26
            cursorShape: Qt.PointingHandCursor
            hoverEnabled: true
            onClicked: Notifs.clearAll()
            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: parent.containsMouse ? Theme.surface1 : Theme.surface0
            }
            StyledText { id: clear; anchors.centerIn: parent; text: "Limpiar"; font.pixelSize: 11 }
        }
    }

    StyledText {
        visible: Notifs.count === 0
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: "Todo al día ✨"
        color: Theme.overlay
        Layout.topMargin: 6
        Layout.bottomMargin: 6
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 280)
        visible: Notifs.count > 0
        clip: true
        spacing: 6
        model: root.items
        boundsBehavior: Flickable.StopAtBounds

        add: Transition { Anim { property: "opacity"; from: 0; to: 1 } }
        removeDisplaced: Transition { Anim { property: "y" } }

        delegate: Rectangle {
            id: card
            required property var modelData
            width: list.width
            implicitHeight: content.implicitHeight + 20
            radius: 18
            color: Theme.surface0

            RowLayout {
                id: content
                x: 12; y: 10
                width: parent.width - 24
                spacing: 10
                Item {
                    Layout.alignment: Qt.AlignTop
                    implicitWidth: 28; implicitHeight: 28
                    IconImage {
                        id: nimg
                        anchors.fill: parent
                        source: Notifs.iconSource(card.modelData.image || card.modelData.appIcon)
                        visible: status === Image.Ready
                    }
                    Icon {
                        anchors.centerIn: parent
                        visible: !nimg.visible
                        text: Icons.bellRing
                        color: Theme.accent
                        font.pixelSize: 18
                    }
                }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    StyledText {
                        Layout.fillWidth: true
                        text: card.modelData.appName
                        color: Theme.overlay
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: card.modelData.summary
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    StyledText {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: card.modelData.body
                        textFormat: Text.StyledText
                        color: Theme.subtext
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }
                IconButton {
                    Layout.alignment: Qt.AlignTop
                    text: Icons.close
                    size: 13
                    implicitHeight: 24
                    onClicked: card.modelData.dismiss()
                }
            }
        }
    }
}
