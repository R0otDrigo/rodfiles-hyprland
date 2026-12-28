pragma Singleton
import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

// Fondo de pantalla actual + lista de fondos en ~/Pictures/Wallpapers
Singleton {
    id: root
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: home + "/Pictures/Wallpapers"
    readonly property string stateFile: home + "/.local/state/aurora/wallpaper"
    property string current: ""
    readonly property alias model: folder
    readonly property int count: folder.count

    FolderListModel {
        id: folder
        folder: "file://" + root.dir
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.PNG", "*.JPG", "*.JPEG"]
        showDirs: false
        sortField: FolderListModel.Name
        onStatusChanged: root.ensureDefault()
    }

    FileView {
        id: state
        path: root.stateFile
        printErrors: false
        onLoaded: root.current = text().trim()
        onLoadFailed: root.ensureDefault()
    }

    // Sin fondo guardado: usar el primero de la carpeta
    function ensureDefault() {
        if (!current && folder.status === FolderListModel.Ready && folder.count > 0)
            set(folder.get(0, "filePath"))
    }

    function set(path) {
        if (!path) return
        current = path
        state.setText(path + "\n")
        // Genera la paleta (matugen) y aplica colores a Aurora, kitty, Hyprland…
        Quickshell.execDetached([home + "/.local/bin/aurora-theme", path])
    }
}
