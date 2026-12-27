import QtQuick
import QtQuick.Layouts
import qs.config

// Botón grande de ajustes rápidos (WiFi, Bluetooth, No molestar, Perfil)
Rectangle {
    id: root
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property bool active: false
    property bool expandable: false
    property bool expanded: false
    signal toggled()
    signal expandClicked()

    implicitHeight: 62
    radius: 20
    color: active ? Theme.accent : (main.containsMouse ? Theme.surface1 : Theme.surface0)
    Behavior on color { CAnim {} }
    scale: main.pressed ? 0.97 : 1
    Behavior on scale { Anim { duration: Theme.fast } }

    MouseArea {
        id: main
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled()
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 8
        spacing: 10

        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            radius: 18
            color: root.active ? Qt.rgba(0, 0, 0, 0.14) : Theme.surface1
            Behavior on color { CAnim {} }
            Icon {
                anchors.centerIn: parent
                text: root.icon
                color: root.active ? Theme.crust : Theme.text
                font.pixelSize: 18
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            StyledText {
                Layout.fillWidth: true
                text: root.title
                font.weight: Font.DemiBold
                color: root.active ? Theme.crust : Theme.text
                elide: Text.ElideRight
            }
            StyledText {
                Layout.fillWidth: true
                text: root.subtitle
                visible: text.length > 0
                font.pixelSize: 11
                color: root.active ? Qt.rgba(0.07, 0.07, 0.1, 0.75) : Theme.subtext
                elide: Text.ElideRight
            }
        }

        IconButton {
            visible: root.expandable
            text: Icons.chevron
            color: root.active ? Theme.crust : Theme.text
            hoverColor: Qt.rgba(0, 0, 0, 0.12)
            rotation: root.expanded ? 90 : 0
            Behavior on rotation { Anim {} }
            onClicked: root.expandClicked()
        }
    }
}
