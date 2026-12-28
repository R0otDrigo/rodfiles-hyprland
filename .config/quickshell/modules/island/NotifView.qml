import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import qs.config
import qs.services
import qs.components

// Notificación emergente dentro de la isla
Item {
    id: root
    property var entry: null
    // Se conserva la última para que no se vacíe durante la animación de cierre
    property var shown: null
    onEntryChanged: if (entry) shown = entry
    implicitHeight: col.implicitHeight

    readonly property var n: shown?.notif ?? null
    readonly property var actions: (n?.actions ?? []).filter(a => a.identifier !== "default")

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 10

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                Layout.alignment: Qt.AlignTop
                radius: 14
                color: root.shown?.critical ? Theme.red : Theme.surface0
                IconImage {
                    id: img
                    anchors.centerIn: parent
                    implicitSize: 28
                    source: Notifs.iconSource(root.shown?.icon ?? "")
                    visible: status === Image.Ready
                }
                Icon {
                    anchors.centerIn: parent
                    visible: !img.visible
                    text: root.shown?.critical ? Icons.batteryAlert : Icons.bellRing
                    color: root.shown?.critical ? Theme.crust : Theme.accent
                    font.pixelSize: 20
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2
                RowLayout {
                    Layout.fillWidth: true
                    StyledText {
                        text: root.shown?.appName || "Notificación"
                        color: Theme.overlay
                        font.pixelSize: 11
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }
                    StyledText { text: "ahora"; color: Theme.overlay; font.pixelSize: 11 }
                }
                StyledText {
                    Layout.fillWidth: true
                    text: root.shown?.summary ?? ""
                    font.weight: Font.DemiBold
                    font.pixelSize: 14
                    elide: Text.ElideRight
                }
                StyledText {
                    Layout.fillWidth: true
                    visible: text.length > 0
                    text: root.shown?.body ?? ""
                    textFormat: Text.StyledText
                    color: Theme.subtext
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }

            IconButton {
                Layout.alignment: Qt.AlignTop
                text: Icons.close
                size: 14
                implicitHeight: 26
                onClicked: if (root.shown) Notifs.drop(root.shown.uid)
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: root.actions.length > 0
            spacing: 6
            Repeater {
                model: root.actions
                delegate: MouseArea {
                    id: act
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 30
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { modelData.invoke(); if (root.shown) Notifs.drop(root.shown.uid) }
                    Rectangle {
                        anchors.fill: parent
                        radius: 12
                        color: act.containsMouse ? Theme.surface1 : Theme.surface0
                        Behavior on color { CAnim { duration: Theme.fast } }
                    }
                    StyledText {
                        anchors.centerIn: parent
                        text: act.modelData.text
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }

    // Clic en la notificación -> acción por defecto (p. ej. abrir el chat)
    TapHandler {
        onTapped: {
            const def = (root.n?.actions ?? []).find(a => a.identifier === "default")
            if (def) def.invoke()
            if (root.shown) Notifs.drop(root.shown.uid)
        }
    }
}
