import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services
import qs.components

// Buscador de apps y carpetas dentro de la isla
ColumnLayout {
    id: root
    spacing: 10
    property bool active: false

    readonly property var results: {
        const q = search.text
        const apps = Apps.searchApps(q).map(a => ({ kind: "app", app: a }))
        const dirs = Apps.searchDirs(q).map(p => ({ kind: "dir", path: p }))
        return apps.concat(dirs)
    }

    onActiveChanged: {
        if (active) {
            search.text = ""
            list.currentIndex = 0
            Apps.refreshDirs()
            Qt.callLater(() => search.forceActiveFocus())
        }
    }
    onResultsChanged: list.currentIndex = 0

    function activate(item) {
        if (!item) return
        Panels.closeAll()
        if (item.kind === "app") Apps.launch(item.app)
        else Apps.openDir(item.path)
    }

    // ---- Cuadro de búsqueda ----
    Rectangle {
        Layout.fillWidth: true
        implicitHeight: 46
        radius: 23
        color: Theme.surface0

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 10
            Icon { text: Icons.search; color: Theme.accent; font.pixelSize: 18 }
            TextField {
                id: search
                Layout.fillWidth: true
                background: null
                color: Theme.text
                font.family: Theme.font
                font.pixelSize: 15
                placeholderText: "Buscar apps y carpetas…"
                placeholderTextColor: Theme.overlay
                selectByMouse: true

                Keys.onDownPressed: list.incrementCurrentIndex()
                Keys.onUpPressed: list.decrementCurrentIndex()
                Keys.onTabPressed: list.incrementCurrentIndex()
                Keys.onReturnPressed: root.activate(root.results[list.currentIndex])
                Keys.onEnterPressed: root.activate(root.results[list.currentIndex])
                Keys.onEscapePressed: Panels.closeAll()
            }
        }
    }

    // ---- Resultados ----
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: contentHeight
        interactive: false
        model: root.results
        keyNavigationWraps: true
        currentIndex: 0

        highlightFollowsCurrentItem: true
        highlightMoveDuration: Theme.fast
        highlightResizeDuration: Theme.fast
        highlight: Rectangle {
            radius: 16
            color: Qt.alpha(Theme.accent, 0.16)
            border.width: 1
            border.color: Qt.alpha(Theme.accent, 0.35)
        }

        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool isApp: modelData.kind === "app"
            readonly property bool firstOfKind: index === 0 || root.results[index - 1].kind !== modelData.kind
            width: list.width
            height: (firstOfKind ? 26 : 0) + 50

            StyledText {
                visible: row.firstOfKind
                x: 8
                height: 26
                text: row.isApp ? "Apps" : "Carpetas"
                color: Theme.overlay
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            MouseArea {
                id: area
                y: row.firstOfKind ? 26 : 0
                width: parent.width
                height: 50
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onEntered: list.currentIndex = row.index
                onClicked: root.activate(row.modelData)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Item {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        IconImage {
                            id: appIcon
                            anchors.fill: parent
                            visible: row.isApp && status === Image.Ready
                            source: row.isApp ? Quickshell.iconPath(row.modelData.app.icon, true) : ""
                        }
                        Rectangle {
                            anchors.fill: parent
                            visible: !appIcon.visible
                            radius: 10
                            color: Theme.surface0
                            Icon {
                                anchors.centerIn: parent
                                text: row.isApp ? Icons.apps : Icons.folder
                                color: row.isApp ? Theme.accent : Theme.yellow
                                font.pixelSize: 18
                            }
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        StyledText {
                            Layout.fillWidth: true
                            text: row.isApp ? row.modelData.app.name
                                            : row.modelData.path.slice(row.modelData.path.lastIndexOf("/") + 1)
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        StyledText {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: row.isApp ? (row.modelData.app.genericName || row.modelData.app.comment || "")
                                            : Apps.pretty(row.modelData.path)
                            color: Theme.subtext
                            font.pixelSize: 11
                            elide: Text.ElideMiddle
                        }
                    }

                    StyledText {
                        visible: row.index === list.currentIndex
                        text: "↵"
                        color: Theme.overlay
                    }
                }
            }
        }
    }

    StyledText {
        visible: root.results.length === 0
        Layout.fillWidth: true
        Layout.bottomMargin: 6
        horizontalAlignment: Text.AlignHCenter
        text: "Sin resultados para “" + search.text + "”"
        color: Theme.overlay
    }
}
