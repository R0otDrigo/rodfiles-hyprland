import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import qs.config
import qs.services
import qs.components

// Lo que se ve en la pantalla bloqueada
Item {
    id: root
    required property var lock

    // Entrada: aparece con fundido; salida: se desvanece y crece un poco
    opacity: 0
    scale: LockState.unlocking ? 1.06 : 1
    Component.onCompleted: opacity = 1
    states: State {
        when: LockState.unlocking
        PropertyChanges { root.opacity: 0 }
    }
    Behavior on opacity { Anim { duration: 450 } }
    Behavior on scale { Anim { duration: 450 } }

    // ---- Fondo animado ----
    Rectangle { anchors.fill: parent; color: Theme.crust }
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 64; blur: 1.0 }

        component Blob: Rectangle {
            id: b
            property real fx: 0.5
            property real fy: 0.5
            property real drift: 0.12
            property int period: 24000
            property real t: 0
            width: Math.min(root.width, root.height) * 0.75
            height: width
            radius: width / 2
            opacity: 0.3
            x: root.width * (fx + Math.sin(t * 6.283) * drift) - width / 2
            y: root.height * (fy + Math.cos(t * 6.283) * drift) - height / 2
            NumberAnimation on t { from: 0; to: 1; duration: b.period; loops: Animation.Infinite }
        }
        Blob { color: Theme.accent; fx: 0.25; fy: 0.32; period: 27000 }
        Blob { color: Theme.blue;   fx: 0.76; fy: 0.36; period: 33000; drift: 0.1 }
        Blob { color: Theme.teal;   fx: 0.52; fy: 0.86; period: 22000; drift: 0.14; opacity: 0.2 }
    }
    // Fondo de pantalla difuminado (si hay uno)
    Image {
        anchors.fill: parent
        source: Wallpaper.current ? "file://" + Wallpaper.current : ""
        sourceSize: Qt.size(root.width / 2, root.height / 2)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: status === Image.Ready
        layer.enabled: true
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 64; blur: 0.8; brightness: -0.15 }
    }
    Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.35) }

    // ---- Reloj ----
    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.12
        spacing: 0
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Time.time
            font.pixelSize: 120
            font.weight: Font.Light
        }
        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Time.longDate.charAt(0).toUpperCase() + Time.longDate.slice(1)
            color: Theme.subtext
            font.pixelSize: 20
        }
    }

    // ---- Usuario y contraseña ----
    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.52
        spacing: 14

        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            width: 104; height: 104; radius: 52
            gradient: Gradient {
                GradientStop { position: 0; color: Theme.accent }
                GradientStop { position: 1; color: Theme.blue }
            }
            border.width: 3
            border.color: Qt.rgba(1, 1, 1, 0.15)
            StyledText {
                anchors.centerIn: parent
                text: (Quickshell.env("USER") || "?").charAt(0).toUpperCase()
                color: Theme.crust
                font.pixelSize: 46
                font.weight: Font.Bold
            }
            Rectangle {
                anchors.centerIn: parent
                width: parent.width + 14; height: width; radius: width / 2
                color: "transparent"
                border.width: 3
                border.color: Theme.accent
                opacity: root.lock.busy ? 0.9 : 0
                Behavior on opacity { Anim {} }
                SequentialAnimation on scale {
                    running: root.lock.busy
                    loops: Animation.Infinite
                    NumberAnimation { to: 1.08; duration: 600; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InOutSine }
                }
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Quickshell.env("USER")
            font.pixelSize: 22
            font.weight: Font.DemiBold
        }

        Rectangle {
            id: field
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 6
            width: 340; height: 52
            radius: 26
            color: Qt.rgba(0.12, 0.12, 0.18, 0.85)
            border.width: 1
            border.color: root.lock.status ? Theme.red : Qt.alpha(Theme.accent, 0.6)
            Behavior on border.color { CAnim {} }

            property real shakeX: 0
            transform: Translate { x: field.shakeX }
            SequentialAnimation {
                id: shake
                NumberAnimation { target: field; property: "shakeX"; to: -14; duration: 50 }
                NumberAnimation { target: field; property: "shakeX"; to: 12; duration: 70 }
                NumberAnimation { target: field; property: "shakeX"; to: -8; duration: 70 }
                NumberAnimation { target: field; property: "shakeX"; to: 5; duration: 70 }
                NumberAnimation { target: field; property: "shakeX"; to: 0; duration: 60 }
            }
            Connections {
                target: root.lock
                function onFailuresChanged() {
                    if (root.lock.failures > 0) { shake.restart(); pw.text = ""; pw.forceActiveFocus() }
                }
            }

            TextField {
                id: pw
                anchors.fill: parent
                anchors.leftMargin: 22
                anchors.rightMargin: 56
                background: null
                color: "transparent"
                selectionColor: "transparent"
                selectedTextColor: "transparent"
                cursorDelegate: Item {}
                echoMode: TextInput.Password
                enabled: !root.lock.busy
                focus: true
                font.pixelSize: 16
                Component.onCompleted: forceActiveFocus()
                onTextChanged: if (text.length > 0) root.lock.status = ""
                onAccepted: root.lock.submit(text)
                Keys.onEscapePressed: text = ""
            }

            StyledText {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                visible: pw.text.length === 0
                text: "Contraseña"
                color: Theme.overlay
                font.pixelSize: 15
            }

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 22
                anchors.verticalCenter: parent.verticalCenter
                spacing: 7
                Repeater {
                    model: Math.min(pw.text.length, 22)
                    Rectangle {
                        width: 9; height: 9; radius: 4.5
                        color: Theme.text
                        scale: 0
                        Component.onCompleted: scale = 1
                        Behavior on scale { Anim { duration: Theme.fast; easing.bezierCurve: Theme.expressive } }
                    }
                }
            }

            MouseArea {
                id: go
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 40; height: 40
                cursorShape: Qt.PointingHandCursor
                onClicked: root.lock.submit(pw.text)
                Rectangle {
                    anchors.fill: parent
                    radius: 20
                    color: pw.text.length > 0 ? Theme.accent : Theme.surface0
                    scale: go.pressed ? 0.9 : 1
                    Behavior on color { CAnim {} }
                    Behavior on scale { Anim { duration: Theme.fast } }
                }
                Icon {
                    anchors.centerIn: parent
                    visible: !root.lock.busy
                    text: Icons.chevron
                    color: pw.text.length > 0 ? Theme.crust : Theme.overlay
                    font.pixelSize: 20
                }
                Icon {
                    anchors.centerIn: parent
                    visible: root.lock.busy
                    text: Icons.refresh
                    color: Theme.crust
                    RotationAnimation on rotation {
                        running: root.lock.busy
                        loops: Animation.Infinite
                        from: 0; to: 360; duration: 800
                    }
                }
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredHeight: 18
            text: root.lock.status
            color: Theme.red
            font.pixelSize: 13
            opacity: root.lock.status ? 1 : 0
            Behavior on opacity { Anim {} }
        }
    }

    // ---- Abajo: música, batería y suspender ----
    Rectangle {
        visible: !!Media.player
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 24
        width: 360
        height: mediaView.implicitHeight + 24
        radius: 22
        color: Qt.rgba(0.12, 0.12, 0.18, 0.85)
        MediaCardLock { id: mediaView; anchors.fill: parent; anchors.margins: 12 }
    }

    RowLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 10

        Row {
            visible: Battery.available
            spacing: 6
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: Icons.battery(Battery.level, Battery.charging)
                color: Battery.charging ? Theme.green : Battery.percent <= 20 ? Theme.yellow : Theme.text
                font.pixelSize: 18
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Battery.percent + "%"
                color: Theme.subtext
            }
        }
        IconButton {
            text: Icons.sleep
            implicitHeight: 42
            size: 18
            background: Qt.rgba(1, 1, 1, 0.06)
            onClicked: Quickshell.execDetached(["systemctl", "suspend"])
        }
    }
}
