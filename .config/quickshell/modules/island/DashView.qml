import QtQuick
import QtQuick.Layouts
import qs.config
import qs.services
import qs.components

// Panel de la isla: reloj grande, calendario, música y consumo de recursos
ColumnLayout {
    spacing: 16

RowLayout {
    id: root
    Layout.fillWidth: true
    spacing: 24
    implicitHeight: Math.max(calCol.implicitHeight, infoCol.implicitHeight)

    readonly property real cellW: 44
    property int month: Time.now.getMonth()
    property int year: Time.now.getFullYear()
    function shift(d) {
        let m = month + d, y = year
        if (m < 0) { m = 11; y-- } else if (m > 11) { m = 0; y++ }
        month = m; year = y
    }

    // ---- Izquierda: calendario ----
    ColumnLayout {
        id: calCol
        Layout.preferredWidth: root.cellW * 7
        Layout.alignment: Qt.AlignTop
        spacing: 8

        RowLayout {
            Layout.fillWidth: true
            StyledText {
                Layout.fillWidth: true
                text: {
                    const s = new Date(root.year, root.month, 1).toLocaleDateString(Time.locale, "MMMM yyyy")
                    return s.charAt(0).toUpperCase() + s.slice(1)
                }
                font.pixelSize: 15
                font.weight: Font.Bold
            }
            IconButton { text: Icons.chevronLeft; onClicked: root.shift(-1) }
            IconButton { text: Icons.chevron; onClicked: root.shift(1) }
        }

        // Cabecera de días (semana empieza en lunes)
        Grid {
            Layout.fillWidth: true
            columns: 7
            Repeater {
                model: ["lu", "ma", "mi", "ju", "vi", "sá", "do"]
                StyledText {
                    required property string modelData
                    width: root.cellW
                    text: modelData
                    horizontalAlignment: Text.AlignHCenter
                    color: Theme.overlay
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }

        // 6 semanas x 7 días
        Grid {
            id: grid
            Layout.fillWidth: true
            columns: 7
            readonly property int offset: (new Date(root.year, root.month, 1).getDay() + 6) % 7
            readonly property date start: new Date(root.year, root.month, 1 - offset)

            Repeater {
                model: 42
                delegate: Item {
                    id: cell
                    required property int index
                    readonly property date d: new Date(grid.start.getFullYear(), grid.start.getMonth(), grid.start.getDate() + index)
                    readonly property bool inMonth: d.getMonth() === root.month
                    readonly property bool isToday: d.toDateString() === Time.now.toDateString()
                    width: root.cellW
                    height: 34

                    Rectangle {
                        anchors.centerIn: parent
                        width: 30; height: 30; radius: 15
                        color: cell.isToday ? Theme.accent : hov.hovered ? Theme.surface0 : "transparent"
                        Behavior on color { CAnim { duration: Theme.fast } }
                    }
                    HoverHandler { id: hov }
                    StyledText {
                        anchors.centerIn: parent
                        text: cell.d.getDate()
                        color: cell.isToday ? Theme.crust : cell.inMonth ? Theme.text : Theme.surface2
                        font.weight: cell.isToday ? Font.Bold : Font.Normal
                    }
                }
            }
        }
    }

    Rectangle {
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        color: Theme.border
    }

    // ---- Derecha: hora y música ----
    ColumnLayout {
        id: infoCol
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: 4

        StyledText {
            text: Time.time
            font.pixelSize: 56
            font.weight: Font.Light
        }
        StyledText {
            text: {
                const s = Time.longDate
                return s.charAt(0).toUpperCase() + s.slice(1)
            }
            color: Theme.subtext
            font.pixelSize: 15
        }
        Item { Layout.preferredHeight: 18 }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: media.implicitHeight + 28
            radius: 22
            color: Theme.surface0
            MediaView {
                id: media
                anchors.fill: parent
                anchors.margins: 14
            }
        }
    }
}

    Rectangle { Layout.fillWidth: true; Layout.preferredHeight: 1; color: Theme.border }

    SysView { Layout.fillWidth: true }
}
