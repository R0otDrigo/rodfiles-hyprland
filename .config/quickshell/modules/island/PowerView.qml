import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components

// Menú de energía: ←/→ para elegir, Enter para ejecutar, Esc para cerrar
Item {
    id: root
    property bool active: false
    property int current: 0
    implicitHeight: col.implicitHeight

    readonly property var actions: [
        { icon: Icons.lock,   label: "Bloquear",      color: Theme.accent, cmd: ["qs", "ipc", "call", "lock", "lock"] },
        { icon: Icons.sleep,  label: "Suspender",     color: Theme.blue,   cmd: ["systemctl", "suspend"] },
        { icon: Icons.logout, label: "Cerrar sesión", color: Theme.yellow, cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { icon: Icons.reboot, label: "Reiniciar",     color: Theme.peach,  cmd: ["systemctl", "reboot"] },
        { icon: Icons.power,  label: "Apagar",        color: Theme.red,    cmd: ["systemctl", "poweroff"] }
    ]

    function run(i) {
        Panels.closeAll()
        Quickshell.execDetached(actions[i].cmd)
    }

    onActiveChanged: if (active) { current = 0; Qt.callLater(() => keys.forceActiveFocus()) }

    Item {
        id: keys
        focus: true
        Keys.onLeftPressed: root.current = (root.current + root.actions.length - 1) % root.actions.length
        Keys.onRightPressed: root.current = (root.current + 1) % root.actions.length
        Keys.onTabPressed: root.current = (root.current + 1) % root.actions.length
        Keys.onReturnPressed: root.run(root.current)
        Keys.onEnterPressed: root.run(root.current)
        Keys.onEscapePressed: Panels.closeAll()
    }

    ColumnLayout {
        id: col
        width: parent.width
        spacing: 12

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: "¿Qué quieres hacer?"
            color: Theme.subtext
            font.weight: Font.DemiBold
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Repeater {
                model: root.actions
                delegate: MouseArea {
                    id: btn
                    required property var modelData
                    required property int index
                    readonly property bool sel: root.current === index
                    Layout.fillWidth: true
                    implicitHeight: 96
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: root.current = index
                    onClicked: root.run(index)

                    Rectangle {
                        anchors.fill: parent
                        radius: 22
                        color: btn.sel ? btn.modelData.color : Theme.surface0
                        scale: btn.pressed ? 0.94 : btn.sel ? 1.04 : 1
                        Behavior on color { CAnim { duration: Theme.fast } }
                        Behavior on scale { Anim { duration: Theme.normal; easing.bezierCurve: Theme.expressive } }
                    }
                    ColumnLayout {
                        anchors.centerIn: parent
                        spacing: 8
                        Icon {
                            Layout.alignment: Qt.AlignHCenter
                            text: btn.modelData.icon
                            color: btn.sel ? Theme.crust : btn.modelData.color
                            font.pixelSize: 28
                        }
                        StyledText {
                            Layout.alignment: Qt.AlignHCenter
                            text: btn.modelData.label
                            color: btn.sel ? Theme.crust : Theme.text
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }
    }
}
