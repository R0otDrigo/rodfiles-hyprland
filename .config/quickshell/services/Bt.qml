pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property var devices: (adapter?.devices?.values ?? [])
        .filter(d => d.paired || d.connected || (adapter?.discovering && d.name))
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired))
    readonly property var connected: devices.filter(d => d.connected)

    function toggle() { if (adapter) adapter.enabled = !adapter.enabled }
    function scan(on) { if (adapter) adapter.discovering = on }
    function activate(d) {
        if (d.connected) d.disconnect()
        else if (!d.paired) { d.trusted = true; d.pair() }
        else d.connect()
    }
}
