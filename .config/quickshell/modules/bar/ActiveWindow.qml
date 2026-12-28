import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.config
import qs.components

// Ventana activa: icono de la app + nombre limpio + lo útil del título
// (p. ej. "Discord · #general", "Firefox · YouTube").
RowLayout {
    id: root
    property real maxWidth: 400

    readonly property var tl: Hyprland.activeToplevel
    readonly property string appId: tl?.wayland?.appId ?? tl?.lastIpcObject?.class ?? ""
    readonly property string rawTitle: tl?.title ?? ""
    readonly property var entry: appId ? DesktopEntries.heuristicLookup(appId) : null
    readonly property string appName: entry?.name || prettify(appId)
    readonly property string detail: cleanTitle(rawTitle, appName)
    readonly property string iconSrc: entry?.icon ? Quickshell.iconPath(entry.icon, true) : ""

    visible: rawTitle.length > 0 || appId.length > 0
    spacing: 7

    function prettify(id) {
        const s = id.split(".").pop().replace(/[-_]/g, " ")
        return s.charAt(0).toUpperCase() + s.slice(1)
    }

    // Quita el nombre de la app del principio o el final del título
    function cleanTitle(t, name) {
        if (!t) return ""
        const names = [name, "Mozilla Firefox", "Firefox", "Discord", "Visual Studio Code", "Code"]
            .filter(n => n).map(n => n.toLowerCase())
        let parts = t.split(/\s+[—–\-|·]\s+/)
        while (parts.length > 1 && names.includes(parts[parts.length - 1].trim().toLowerCase())) parts.pop()
        while (parts.length > 1 && names.includes(parts[0].trim().toLowerCase())) parts.shift()
        const out = parts.join(" · ").trim()
        return names.includes(out.toLowerCase()) ? "" : out
    }

    Item {
        Layout.preferredWidth: 18
        Layout.preferredHeight: 18
        Image {
            anchors.fill: parent
            visible: root.iconSrc !== ""
            source: root.iconSrc
            sourceSize: Qt.size(36, 36)
            smooth: true
            asynchronous: true
        }
        StyledText {
            anchors.centerIn: parent
            visible: root.iconSrc === ""
            text: Icons.window ?? ""
            color: Theme.subtext
        }
    }

    StyledText {
        text: root.appName
        color: Theme.text
        font.weight: Font.DemiBold
        Layout.maximumWidth: root.maxWidth * 0.4
        elide: Text.ElideRight
    }

    StyledText {
        visible: root.detail.length > 0
        text: "·  " + root.detail
        color: Theme.subtext
        elide: Text.ElideRight
        Layout.maximumWidth: Math.max(0, root.maxWidth - 140)
    }
}
