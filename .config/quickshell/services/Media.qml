pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

// Reproductor activo (Spotify, Firefox, mpv, ...)
Singleton {
    // Ignora pestañas que solo "se anuncian" sin reproducir nada (p. ej. WhatsApp Web):
    // se muestran si están sonando o si tienen artista o duración reales.
    readonly property var players: Mpris.players.values.filter(p =>
        p.isPlaying || (p.trackArtist && p.trackArtist.length > 0) || (p.length ?? 0) > 0)
    readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle || "Sin título"
    readonly property string artist: player?.trackArtist || player?.identity || ""
    readonly property string art: player?.trackArtUrl ?? ""

    function toggle() { if (player?.canTogglePlaying) player.togglePlaying() }
    function next() { if (player?.canGoNext) player.next() }
    function prev() { if (player?.canGoPrevious) player.previous() }
}
