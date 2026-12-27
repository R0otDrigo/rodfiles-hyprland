import QtQuick
import qs.config
import qs.services
import qs.components

// Estado normal: ecualizador si suena música + hora + fecha
Row {
    spacing: 10
    height: Theme.barHeight

    // Barras animadas cuando hay música sonando
    Row {
        id: eq
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        visible: width > 0.5
        width: Media.playing ? implicitWidth : 0
        clip: true
        Behavior on width { Anim {} }
        Repeater {
            model: 4
            Rectangle {
                required property int index
                anchors.bottom: parent.bottom
                width: 3; radius: 1.5
                color: Theme.accent
                height: 4
                SequentialAnimation on height {
                    running: Media.playing
                    loops: Animation.Infinite
                    NumberAnimation { to: 6 + (index * 5) % 9; duration: 260 + index * 70; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 3; duration: 220 + index * 50; easing.type: Easing.InOutSine }
                }
            }
        }
    }

    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Time.time
        font.pixelSize: 14
        font.weight: Font.Bold
    }
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: 4; height: 4; radius: 2
        color: Theme.overlay
    }
    StyledText {
        anchors.verticalCenter: parent.verticalCenter
        text: Time.shortDate
        color: Theme.subtext
    }
    Icon {
        anchors.verticalCenter: parent.verticalCenter
        visible: Notifs.dnd
        text: Icons.bellOff
        color: Theme.overlay
        font.pixelSize: 14
    }
}
