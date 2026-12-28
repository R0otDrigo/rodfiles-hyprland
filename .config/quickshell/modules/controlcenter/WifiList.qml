import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

ColumnLayout {
    id: root
    spacing: 4
    property string askFor: ""   // red que pide contraseña

    RowLayout {
        Layout.fillWidth: true
        StyledText {
            Layout.fillWidth: true
            text: "Redes disponibles"
            color: Theme.subtext
            font.weight: Font.DemiBold
        }
        IconButton {
            text: Icons.refresh
            size: 15
            RotationAnimation on rotation {
                running: Network.scanning
                loops: Animation.Infinite
                from: 0; to: 360; duration: 900
            }
            onClicked: Network.rescan()
        }
    }

    StyledText {
        visible: Network.error.length > 0
        Layout.fillWidth: true
        text: Network.error
        color: Theme.red
        font.pixelSize: 11
        wrapMode: Text.Wrap
    }

    Repeater {
        model: Network.networks.slice(0, 8)
        delegate: ColumnLayout {
            id: net
            required property var modelData
            Layout.fillWidth: true
            spacing: 4

            MouseArea {
                id: rowArea
                Layout.fillWidth: true
                implicitHeight: 40
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    const n = net.modelData
                    if (n.active) Network.disconnect(n.ssid)
                    else if (n.secure && !n.known) root.askFor = root.askFor === n.ssid ? "" : n.ssid
                    else Network.connect(n.ssid, "")
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: net.modelData.active ? Qt.alpha(Theme.accent, 0.16)
                         : rowArea.containsMouse ? Theme.surface0 : "transparent"
                    Behavior on color { CAnim { duration: Theme.fast } }
                }
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 10
                    Icon {
                        text: Icons.wifi(net.modelData.signal)
                        color: net.modelData.active ? Theme.accent : Theme.text
                    }
                    StyledText {
                        Layout.fillWidth: true
                        text: net.modelData.ssid
                        elide: Text.ElideRight
                        font.weight: net.modelData.active ? Font.DemiBold : Font.Normal
                    }
                    StyledText {
                        visible: Network.connecting === net.modelData.ssid
                        text: "conectando…"
                        color: Theme.overlay
                        font.pixelSize: 11
                    }
                    Icon {
                        visible: net.modelData.secure && !net.modelData.active
                        text: Icons.lock
                        color: Theme.overlay
                        font.pixelSize: 13
                    }
                    Icon {
                        visible: net.modelData.active
                        text: Icons.check
                        color: Theme.accent
                    }
                }
            }

            // Contraseña (solo redes nuevas con seguridad)
            TextField {
                id: pw
                Layout.fillWidth: true
                Layout.leftMargin: 8
                Layout.rightMargin: 8
                visible: root.askFor === net.modelData.ssid
                onVisibleChanged: if (visible) { text = ""; forceActiveFocus() }
                placeholderText: "Contraseña de " + net.modelData.ssid
                placeholderTextColor: Theme.overlay
                echoMode: TextInput.Password
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: Theme.fontSize
                leftPadding: 14
                background: Rectangle {
                    implicitHeight: 38
                    radius: 14
                    color: Theme.surface0
                    border.width: pw.activeFocus ? 1 : 0
                    border.color: Theme.accent
                }
                onAccepted: {
                    Network.connect(net.modelData.ssid, text)
                    root.askFor = ""
                }
                Keys.onEscapePressed: root.askFor = ""
            }
        }
    }

    StyledText {
        visible: Network.networks.length === 0
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        text: Network.wifiEnabled ? "Buscando redes…" : "El WiFi está apagado"
        color: Theme.overlay
        Layout.topMargin: 8
        Layout.bottomMargin: 8
    }
}
