import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components

ColumnLayout {
    id: root
    spacing: 4

    // Buscar dispositivos nuevos mientras la lista está visible
    onVisibleChanged: Bt.scan(visible && Bt.enabled)

    RowLayout {
        Layout.fillWidth: true
        StyledText {
            Layout.fillWidth: true
            text: Bt.adapter?.discovering ? "Buscando dispositivos…" : "Dispositivos"
            color: Theme.subtext
            font.weight: Font.DemiBold
        }
        IconButton {
            text: Icons.chevron
            size: 15
            onClicked: Quickshell.execDetached(["blueman-manager"])
            visible: false
        }
    }

    Repeater {
        model: Bt.devices.slice(0, 8)
        delegate: MouseArea {
            id: dev
            required property var modelData
            Layout.fillWidth: true
            implicitHeight: 40
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Bt.activate(modelData)

            Rectangle {
                anchors.fill: parent
                radius: 14
                color: dev.modelData.connected ? Qt.alpha(Theme.blue, 0.16)
                     : dev.containsMouse ? Theme.surface0 : "transparent"
                Behavior on color { CAnim { duration: Theme.fast } }
            }
            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10
                Icon {
                    text: dev.modelData.connected ? Icons.bluetoothOn : Icons.bluetooth
                    color: dev.modelData.connected ? Theme.blue : Theme.text
                }
                StyledText {
                    Layout.fillWidth: true
                    text: dev.modelData.name || dev.modelData.address
                    elide: Text.ElideRight
                }
                StyledText {
                    text: dev.modelData.pairing ? "emparejando…"
                        : dev.modelData.connected
                          ? (dev.modelData.batteryAvailable ? Math.round(dev.modelData.battery * 100) + "%" : "conectado")
                        : dev.modelData.paired ? "" : "nuevo"
                    color: Theme.overlay
                    font.pixelSize: 11
                }
            }
        }
    }

    StyledText {
        visible: Bt.devices.length === 0
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: Bt.enabled ? "Sin dispositivos. Pon el tuyo en modo emparejamiento." : "El Bluetooth está apagado"
        color: Theme.overlay
        wrapMode: Text.Wrap
        Layout.topMargin: 8
        Layout.bottomMargin: 8
    }
}
