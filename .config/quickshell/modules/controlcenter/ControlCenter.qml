import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Centro de control: se despliega desde la esquina superior derecha
Item {
    id: root
    readonly property bool open: Panels.controlCenter
    property string expanded: ""   // "wifi" | "bt" | ""

    width: 412
    height: open ? body.implicitHeight + 32 : 0
    opacity: open ? 1 : 0
    visible: height > 0.5
    Behavior on height { Anim { duration: Theme.slow; easing.bezierCurve: open ? Theme.expressive : Theme.decel } }
    Behavior on opacity { Anim { duration: open ? Theme.fast : Theme.normal } }

    onOpenChanged: if (!open) expanded = ""

    Rectangle {
        anchors.fill: parent
        radius: 28
        color: Theme.panel
        border.width: 1
        border.color: Theme.border
        clip: true

        ColumnLayout {
            id: body
            x: 16; y: 16
            width: parent.width - 32
            spacing: 14
            // Ligero desplazamiento hacia abajo al abrir
            transform: Translate {
                y: root.open ? 0 : -16
                Behavior on y { Anim { duration: Theme.slow } }
            }

            Header { Layout.fillWidth: true }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                rowSpacing: 10
                columnSpacing: 10

                Tile {
                    Layout.fillWidth: true
                    icon: Network.ethernet ? Icons.ethernet
                        : Network.wifiEnabled ? Icons.wifi(Network.signal || 100) : Icons.wifiOff
                    title: "WiFi"
                    subtitle: !Network.wifiEnabled ? "Apagado"
                            : Network.ssid || (Network.ethernet ? "Cable conectado" : "Sin conexión")
                    active: Network.wifiEnabled
                    expandable: true
                    expanded: root.expanded === "wifi"
                    onToggled: Network.setWifi(!Network.wifiEnabled)
                    onExpandClicked: {
                        root.expanded = root.expanded === "wifi" ? "" : "wifi"
                        if (root.expanded === "wifi") Network.rescan()
                    }
                }
                Tile {
                    Layout.fillWidth: true
                    icon: Bt.enabled ? Icons.bluetooth : Icons.bluetoothOff
                    title: "Bluetooth"
                    subtitle: !Bt.available ? "No disponible"
                            : !Bt.enabled ? "Apagado"
                            : Bt.connected.length > 0 ? Bt.connected[0].name : "Encendido"
                    active: Bt.enabled
                    expandable: Bt.available
                    expanded: root.expanded === "bt"
                    onToggled: Bt.toggle()
                    onExpandClicked: root.expanded = root.expanded === "bt" ? "" : "bt"
                }
                Tile {
                    Layout.fillWidth: true
                    icon: Notifs.dnd ? Icons.bellOff : Icons.bell
                    title: "No molestar"
                    subtitle: Notifs.dnd ? "Activado" : "Desactivado"
                    active: Notifs.dnd
                    onToggled: Notifs.dnd = !Notifs.dnd
                }
                Tile {
                    Layout.fillWidth: true
                    icon: Icons.profile(Battery.profile)
                    title: "Energía"
                    subtitle: Battery.profileName(Battery.profile)
                    active: Battery.profile !== "balanced"
                    onToggled: Battery.cycleProfile()
                }
                Tile {
                    visible: Battery.chargeModes.length > 1
                    Layout.fillWidth: true
                    Layout.columnSpan: 2
                    icon: Battery.conserving ? Icons.batteryHeart : Battery.chargeMode === "Fast" ? Icons.bolt : Icons.batteryCharge
                    title: "Carga de batería"
                    subtitle: Battery.chargeName(Battery.chargeMode)
                    active: Battery.conserving
                    onToggled: Battery.cycleCharge()
                }
            }

            // Lista desplegable de WiFi o Bluetooth
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: root.expanded === "wifi" ? wifi.implicitHeight
                                      : root.expanded === "bt" ? bt.implicitHeight : 0
                Layout.topMargin: root.expanded ? 0 : -14
                visible: Layout.preferredHeight > 0.5
                clip: true
                Behavior on Layout.preferredHeight { Anim { duration: Theme.normal } }
                Behavior on Layout.topMargin { Anim { duration: Theme.normal } }

                WifiList {
                    id: wifi
                    width: parent.width
                    opacity: root.expanded === "wifi" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { Anim {} }
                }
                BtList {
                    id: bt
                    width: parent.width
                    opacity: root.expanded === "bt" ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { Anim {} }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 8
                StyledSlider {
                    Layout.fillWidth: true
                    icon: Icons.volume(Audio.volume, Audio.muted)
                    value: Audio.volume
                    dimmed: Audio.muted
                    onMoved: v => Audio.setVolume(v)
                    onIconClicked: Audio.toggleMute()
                }
                StyledSlider {
                    Layout.fillWidth: true
                    icon: Audio.micMuted ? Icons.micOff : Icons.mic
                    value: Audio.micVolume
                    dimmed: Audio.micMuted
                    accent: Theme.blue
                    onMoved: v => Audio.setMic(v)
                    onIconClicked: Audio.toggleMic()
                }
                StyledSlider {
                    Layout.fillWidth: true
                    icon: Icons.brightness(Brightness.value)
                    value: Brightness.value
                    accent: Theme.yellow
                    onMoved: v => Brightness.set(v)
                }
            }

            Rectangle {
                Layout.fillWidth: true
                visible: !!Media.player
                implicitHeight: media.implicitHeight + 24
                radius: 20
                color: Theme.surface0
                MediaCard { id: media; anchors.fill: parent; anchors.margins: 12 }
            }

            NotifList { Layout.fillWidth: true }
        }
    }
}
