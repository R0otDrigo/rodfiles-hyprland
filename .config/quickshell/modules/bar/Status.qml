import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Grupo de iconos de estado; clic -> centro de control
MouseArea {
    id: root
    implicitWidth: row.implicitWidth + 20
    implicitHeight: 30
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: { Panels.dashboard = false; Panels.controlCenter = !Panels.controlCenter }
    onWheel: e => Audio.setVolume(Audio.volume + (e.angleDelta.y > 0 ? 0.05 : -0.05))

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: Panels.controlCenter ? Theme.accent
             : root.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
        Behavior on color { CAnim {} }
    }

    readonly property color fg: Panels.controlCenter ? Theme.crust : Theme.text

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 10

        Icon {
            text: Network.ethernet ? Icons.ethernet
                : !Network.wifiEnabled || !Network.ssid ? Icons.wifiOff
                : Icons.wifi(Network.signal)
            color: !Network.connected && !Panels.controlCenter ? Theme.overlay : root.fg
        }
        Icon {
            visible: Bt.available
            text: !Bt.enabled ? Icons.bluetoothOff : Bt.connected.length > 0 ? Icons.bluetoothOn : Icons.bluetooth
            color: !Bt.enabled && !Panels.controlCenter ? Theme.overlay : root.fg
        }
        Icon {
            text: Icons.volume(Audio.volume, Audio.muted)
            color: root.fg
        }
        Icon {
            visible: Audio.micMuted
            text: Icons.micOff
            color: Panels.controlCenter ? Theme.crust : Theme.red
        }
        RowLayout {
            visible: Battery.available
            spacing: 4
            Icon {
                text: Icons.battery(Battery.level, Battery.charging)
                color: Panels.controlCenter ? Theme.crust
                     : Battery.charging ? Theme.green
                     : Battery.percent <= 10 ? Theme.red
                     : Battery.percent <= 20 ? Theme.yellow : Theme.text
                font.pixelSize: 17
                SequentialAnimation on opacity {
                    running: Battery.percent <= 10 && !Battery.onAc
                    loops: Animation.Infinite
                    NumberAnimation { to: 0.3; duration: 600 }
                    NumberAnimation { to: 1; duration: 600 }
                }
            }
            Icon {
                visible: Battery.conserving
                text: Icons.batteryHeart
                color: Panels.controlCenter ? Theme.crust : Theme.green
                font.pixelSize: 13
            }
            StyledText {
                text: Battery.percent + "%"
                color: root.fg
                font.weight: Font.DemiBold
            }
        }
    }
}
