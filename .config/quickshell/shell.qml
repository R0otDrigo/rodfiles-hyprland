//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Aurora
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

// Aurora: shell de escritorio para Hyprland hecho con Quickshell
import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import qs.modules.bar
import qs.modules.lock
import qs.modules.background

ShellRoot {
    Variants {
        model: Quickshell.screens
        Background {}
    }

    Variants {
        model: Quickshell.screens
        Bar {}
    }

    Lock {}

    IpcHandler {
        target: "lock"
        function lock(): void { LockState.lock() }
        function isLocked(): bool { return LockState.locked }
    }

    // Inicia servicios que no tienen interfaz propia
    readonly property var _battery: Battery.available

    // Control desde Hyprland:  qs ipc call <target> <función>
    IpcHandler {
        target: "audio"
        function up(): void { Audio.setVolume(Audio.volume + 0.05) }
        function down(): void { Audio.setVolume(Audio.volume - 0.05) }
        function mute(): void { Audio.toggleMute() }
        function mic(): void { Audio.toggleMic() }
    }

    IpcHandler {
        target: "brightness"
        function up(): void { Brightness.set(Brightness.value + 0.05) }
        function down(): void { Brightness.set(Brightness.value - 0.05) }
    }

    IpcHandler {
        target: "media"
        function toggle(): void { Media.toggle() }
        function next(): void { Media.next() }
        function prev(): void { Media.prev() }
    }

    IpcHandler {
        target: "wallpaper"
        function set(path: string): void { Wallpaper.set(path) }
    }

    IpcHandler {
        target: "battery"
        function cycleCharge(): void { Battery.cycleCharge() }
        function setCharge(mode: string): void { Battery.setCharge(mode) }
        function chargeMode(): string { return Battery.chargeMode }
    }

    IpcHandler {
        target: "panel"
        function controlCenter(): void { Panels.dashboard = false; Panels.controlCenter = !Panels.controlCenter }
        function dashboard(): void { Panels.controlCenter = false; Panels.dashboard = !Panels.dashboard }
        function dnd(): void { Notifs.dnd = !Notifs.dnd }
        function launcher(): void { Panels.toggleLauncher() }
        function power(): void { Panels.togglePower() }
        function wallpaper(): void { Panels.toggleWallpaper() }
    }
}
