pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Paleta generada por matugen a partir del fondo de pantalla.
// Lee ~/.local/state/aurora/colors.json; si no existe, usa la paleta por defecto.
Singleton {
    id: root
    readonly property string file: Quickshell.env("HOME") + "/.local/state/aurora/colors.json"

    property color background:           "#11111b"
    property color surfaceLowest:        "#11111b"
    property color surfaceLow:           "#181825"
    property color surface:              "#1e1e2e"
    property color surfaceHigh:          "#313244"
    property color surfaceHighest:       "#45475a"
    property color outlineVariant:       "#585b70"
    property color outline:              "#6c7086"
    property color fgVariant:     "#a6adc8"
    property color fg:            "#cdd6f4"
    property color primary:              "#cba6f7"
    property color fgOnPrimary:            "#11111b"
    property color secondary:            "#89b4fa"
    property color tertiary:             "#94e2d5"
    property color error:                "#f38ba8"

    function apply(json) {
        try {
            const c = JSON.parse(json)
            const pick = k => c[k] ?? null
            const map = {
                background: "background", surfaceLowest: "surface_container_lowest",
                surfaceLow: "surface_container_low", surface: "surface",
                surfaceHigh: "surface_container_high", surfaceHighest: "surface_container_highest",
                outlineVariant: "outline_variant", outline: "outline",
                fgVariant: "on_surface_variant", fg: "on_surface",
                primary: "primary", fgOnPrimary: "on_primary", secondary: "secondary",
                tertiary: "tertiary", error: "error"
            }
            for (const prop in map) {
                const v = pick(map[prop])
                if (v) root[prop] = v
            }
        } catch (e) {
            console.warn("Paleta inválida:", e)
        }
    }

    FileView {
        path: root.file
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: root.apply(text())
    }
}
