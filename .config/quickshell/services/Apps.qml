pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Búsqueda de apps (con las más usadas primero) y de carpetas del usuario
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string stateDir: home + "/.local/state/aurora"
    property var usage: ({})
    property var dirs: []

    readonly property var apps: DesktopEntries.applications.values
        .filter(a => !a.noDisplay)
        .sort((a, b) => a.name.toLowerCase() < b.name.toLowerCase() ? -1 : 1)

    // ---- Puntuación de coincidencia ----
    function score(text, q) {
        if (!text) return 0
        const s = text.toLowerCase()
        if (s === q) return 100
        if (s.startsWith(q)) return 80
        if (s.split(/[\s\-_.\/]+/).some(w => w.startsWith(q))) return 60
        if (s.includes(q)) return 40
        let i = 0
        for (const c of s) if (c === q[i]) i++
        return i === q.length ? 15 : 0
    }

    function searchApps(query) {
        const q = query.trim().toLowerCase()
        const boost = a => Math.min(25, (usage[a.id] ?? 0) * 2)
        if (!q)
            return apps.slice().sort((a, b) => (boost(b) - boost(a)) || (a.name.toLowerCase() < b.name.toLowerCase() ? -1 : 1)).slice(0, 7)
        return apps.map(a => {
            const kw = (a.keywords ?? []).join(" ")
            const sc = Math.max(score(a.name, q), score(a.genericName, q) * 0.8,
                                score(kw, q) * 0.7, score(a.id, q) * 0.6)
            return { a: a, s: sc > 0 ? sc + boost(a) : 0 }
        }).filter(x => x.s > 0).sort((x, y) => y.s - x.s).slice(0, 6).map(x => x.a)
    }

    function searchDirs(query) {
        const q = query.trim().toLowerCase()
        if (q.length < 2) return []
        return dirs.map(p => {
            const name = p.slice(p.lastIndexOf("/") + 1)
            const depth = p.split("/").length
            const sc = Math.max(score(name, q), score(p, q) * 0.4)
            return { p: p, s: sc > 0 ? sc - depth : 0 }
        }).filter(x => x.s > 0).sort((x, y) => y.s - x.s).slice(0, 5).map(x => x.p)
    }

    // ---- Abrir ----
    function launch(a) {
        usage[a.id] = (usage[a.id] ?? 0) + 1
        usageFile.setText(JSON.stringify(usage))
        if (a.runInTerminal) Quickshell.execDetached(["kitty", "-e", ...a.command])
        else a.execute()
    }

    function openDir(path) {
        // yazi en kitty si está instalado; si no, una terminal en esa carpeta
        Quickshell.execDetached(["sh", "-c", 'command -v yazi >/dev/null && exec kitty --directory "$1" yazi "$1" || exec kitty --directory "$1"', "sh", path])
    }

    function pretty(path) { return path.startsWith(home) ? "~" + path.slice(home.length) : path }

    // Lista de carpetas (sin ocultas ni carpetas de dependencias), se renueva al abrir
    function refreshDirs() { if (!dirProc.running) dirProc.running = true }

    Process {
        id: dirProc
        command: ["find", root.home, "-maxdepth", "6", "-type", "d",
                  "(", "-name", ".*", "-o", "-name", "node_modules", "-o", "-name", "__pycache__",
                  "-o", "-name", "target", "-o", "-name", "venv", ")", "-prune", "-o", "-type", "d", "-print"]
        stdout: StdioCollector {
            onStreamFinished: root.dirs = text.split("\n").filter(l => l.length > 0 && l !== root.home)
        }
    }

    FileView {
        id: usageFile
        path: root.stateDir + "/usage.json"
        printErrors: false
        onLoaded: { try { root.usage = JSON.parse(text()) } catch (e) { root.usage = {} } }
    }

    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", stateDir])
        refreshDirs()
    }
}
