import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config
import qs.services
import qs.components

// Batería + botones de energía (con confirmación)
RowLayout {
    spacing: 10

    Icon {
        text: Icons.battery(Battery.level, Battery.charging)
        color: Battery.charging ? Theme.green : Battery.percent <= 20 ? Theme.yellow : Theme.text
        font.pixelSize: 28
    }
    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0
        StyledText {
            text: Battery.available ? Battery.percent + "%" : "Sin batería"
            font.pixelSize: 18
            font.weight: Font.Bold
        }
        StyledText {
            Layout.fillWidth: true
            text: Battery.status + (Battery.watts > 0.5 && !Battery.charging && !Battery.full ? ` · ${Battery.watts.toFixed(1)} W` : "")
            color: Theme.subtext
            font.pixelSize: 11
            elide: Text.ElideRight
        }
    }

    PowerButton { icon: Icons.logout; label: "¿Salir?"; command: ["hyprctl", "dispatch", "hl.dsp.exit()"] }
    PowerButton { icon: Icons.sleep;  label: "¿Suspender?"; command: ["systemctl", "suspend"]; confirm: false }
    PowerButton { icon: Icons.reboot; label: "¿Reiniciar?"; command: ["systemctl", "reboot"] }
    PowerButton { icon: Icons.power;  label: "¿Apagar?"; command: ["systemctl", "poweroff"]; danger: true }
}
