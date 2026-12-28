import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Consumo de recursos dentro del dashboard
ColumnLayout {
    id: root
    spacing: 14

    // Medir solo mientras el dashboard está abierto
    Binding { target: Sysmon; property: "active"; value: Panels.dashboard }

    function heat(t) { return t >= 85 ? Theme.red : t >= 70 ? Theme.peach : Theme.teal }
    function load(v) { return v >= 0.9 ? Theme.red : v >= 0.7 ? Theme.peach : Theme.accent }

    RowLayout {
        Layout.fillWidth: true
        spacing: 0

        Ring {
            Layout.fillWidth: true
            icon: Icons.cpu; label: "CPU"
            value: Sysmon.cpu; color: root.load(Sysmon.cpu)
        }
        Ring {
            Layout.fillWidth: true
            icon: Icons.ram; label: Sysmon.ramUsedGb.toFixed(1) + " / " + Math.round(Sysmon.ramTotalGb) + " GB"
            value: Sysmon.ram; color: root.load(Sysmon.ram)
        }
        Ring {
            Layout.fillWidth: true
            icon: Icons.gpu
            label: Sysmon.gpuAwake ? "NVIDIA · " + Math.round(Sysmon.gpuTemp) + "°" : "NVIDIA"
            value: Sysmon.gpu; color: Theme.teal
            dim: !Sysmon.gpuAwake
            text: Sysmon.gpuAwake ? Math.round(Sysmon.gpu * 100) + "%" : "zzz"
        }
        Ring {
            Layout.fillWidth: true
            icon: Icons.temp; label: "Temperatura"
            value: Sysmon.cpuTemp / 100; color: root.heat(Sysmon.cpuTemp)
            text: Math.round(Sysmon.cpuTemp) + "°"
        }
        Ring {
            Layout.fillWidth: true
            icon: Icons.disk; label: Math.round(Sysmon.diskUsedGb) + " / " + Math.round(Sysmon.diskTotalGb) + " GB"
            value: Sysmon.disk; color: root.load(Sysmon.disk)
        }
    }

    // Historial de CPU y red, y consumo eléctrico
    RowLayout {
        Layout.fillWidth: true
        spacing: 10

        component Card: Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 64
            radius: 18
            color: Theme.surface0
        }

        Card {
            Sparkline {
                anchors.fill: parent
                anchors.margins: 10
                anchors.topMargin: 30
                values: Sysmon.cpuHistory
                max: 1
                color: Theme.accent
            }
            RowLayout {
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12; topMargin: 9 }
                StyledText { text: "CPU"; color: Theme.subtext; font.pixelSize: 11; font.weight: Font.DemiBold }
                Item { Layout.fillWidth: true }
                StyledText { text: Math.round(Sysmon.cpu * 100) + "%"; font.pixelSize: 12; font.weight: Font.Bold }
            }
        }

        Card {
            Sparkline {
                anchors.fill: parent
                anchors.margins: 10
                anchors.topMargin: 30
                values: Sysmon.netHistory
                color: Theme.blue
            }
            RowLayout {
                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12; topMargin: 9 }
                spacing: 4
                Icon { text: Icons.down; color: Theme.blue; font.pixelSize: 13 }
                StyledText { text: Sysmon.fmtBytes(Sysmon.netDown); font.pixelSize: 12; font.weight: Font.Bold }
                Item { Layout.fillWidth: true }
                Icon { text: Icons.up; color: Theme.subtext; font.pixelSize: 13 }
                StyledText { text: Sysmon.fmtBytes(Sysmon.netUp); color: Theme.subtext; font.pixelSize: 12 }
            }
        }

        Card {
            Layout.fillWidth: false
            Layout.preferredWidth: 150
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 0
                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 4
                    Icon { text: Icons.bolt; color: Sysmon.charging ? Theme.green : Theme.yellow; font.pixelSize: 16 }
                    StyledText {
                        text: Sysmon.watts.toFixed(1) + " W"
                        font.pixelSize: 18; font.weight: Font.Bold
                    }
                }
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Sysmon.charging ? "cargando" : "consumo actual"
                    color: Theme.subtext; font.pixelSize: 11
                }
            }
        }
    }
}
