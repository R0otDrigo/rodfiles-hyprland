import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.config
import qs.components

Row {
    id: root
    spacing: 4
    visible: rep.count > 0

    Repeater {
        id: rep
        model: SystemTray.items
        delegate: MouseArea {
            id: item
            required property SystemTrayItem modelData
            width: 26; height: 26
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

            onClicked: e => {
                if (e.button === Qt.LeftButton && !modelData.onlyMenu) modelData.activate()
                else if (e.button === Qt.MiddleButton) modelData.secondaryActivate()
                else if (modelData.hasMenu) {
                    const win = QsWindow.window
                    const p = item.mapToItem(win.contentItem, 0, item.height + 8)
                    modelData.display(win, p.x, p.y)
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: height / 2
                color: item.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
                Behavior on color { CAnim { duration: Theme.fast } }
            }
            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: item.modelData.icon
            }
        }
    }
}
