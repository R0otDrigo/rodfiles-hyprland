pragma Singleton
import QtQuick
import Quickshell

// Colores, fuentes, tamaños y curvas de animación de todo el shell
Singleton {
    // ---- Paleta: sale del fondo de pantalla (ver Colors.qml / matugen) ----
    readonly property color crust:    Colors.surfaceLowest
    readonly property color mantle:   Colors.surfaceLow
    readonly property color base:     Colors.surface
    readonly property color surface0: Colors.surfaceHigh
    readonly property color surface1: Colors.surfaceHighest
    readonly property color surface2: Colors.outlineVariant
    readonly property color overlay:  Colors.outline
    readonly property color subtext:  Colors.fgVariant
    readonly property color text:     Colors.fg

    readonly property color accent:   Colors.primary
    readonly property color onAccent: Colors.fgOnPrimary
    readonly property color blue:     Colors.secondary
    readonly property color teal:     Colors.tertiary
    readonly property color red:      Colors.error
    // Colores con significado fijo (batería, avisos)
    readonly property color green:    "#a6e3a1"
    readonly property color yellow:   "#f9e2af"
    readonly property color peach:    "#fab387"

    readonly property color panel:    Qt.alpha(Colors.surfaceLowest, 0.96)
    readonly property color island:   Colors.surfaceLowest
    readonly property color border:   Qt.alpha(Colors.fg, 0.07)

    // ---- Tipografía ----
    readonly property string font:     "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"
    readonly property int fontSize:    13

    // ---- Medidas ----
    readonly property int barHeight: 38
    readonly property int gap:       8
    readonly property int margin:    12
    readonly property int radius:    22

    // ---- Animación ----
    readonly property int fast:   160
    readonly property int normal: 320
    readonly property int slow:   520

    // Material 3: "emphasized decelerate" y una curva con rebote suave
    readonly property var decel:      [0.05, 0.7, 0.1, 1, 1, 1]
    readonly property var standard:   [0.2, 0, 0, 1, 1, 1]
    readonly property var expressive: [0.38, 1.21, 0.22, 1, 1, 1]
}
