//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic

// Aurora Greeter: pantalla de inicio de sesión para greetd
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Greetd
import qs.config
import qs.components

ShellRoot {
    id: shell

    // Sin greetd (pruebas): se cierra con Esc o a los 20 s
    readonly property bool preview: !Greetd.available
    readonly property var session: ["start-hyprland"]
    readonly property var locale: Qt.locale("es_ES")

    property string user: ""
    property string realName: ""
    property string pending: ""
    property bool busy: false
    property string status: ""
    property int failures: 0

    // Primer usuario normal del sistema
    Process {
        running: true
        command: ["getent", "passwd"]
        stdout: StdioCollector {
            onStreamFinished: {
                for (const line of text.split("\n")) {
                    const f = line.split(":")
                    const uid = parseInt(f[2])
                    if (uid >= 1000 && uid < 60000 && !/nologin|false/.test(f[6] ?? "")) {
                        shell.user = f[0]
                        shell.realName = (f[4] ?? "").split(",")[0]
                        break
                    }
                }
            }
        }
    }

    function login(password) {
        if (busy || !password) return
        status = ""
        busy = true
        if (preview) { fakeTimer.restart(); return }
        pending = password
        Greetd.createSession(user)
    }

    function fail(msg) {
        busy = false
        failures++
        status = msg
    }

    Timer { id: fakeTimer; interval: 900; onTriggered: shell.fail("Modo prueba: greetd no está activo") }
    Timer { running: shell.preview; interval: 20000; onTriggered: Qt.quit() }

    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) {
                Greetd.respond(shell.pending)
                shell.pending = ""
            } else {
                if (error) shell.status = message
                Greetd.respond("")
            }
        }
        function onAuthFailure(message) {
            shell.fail("Contraseña incorrecta")
        }
        function onError(error) {
            shell.fail(error)
        }
        function onReadyToLaunch() {
            Greetd.launch(shell.session)
        }
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            readonly property bool primary: modelData === Quickshell.screens[0]
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: Theme.crust
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "aurora-greeter"
            WlrLayershell.keyboardFocus: primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

            SystemClock { id: clock; precision: SystemClock.Seconds }

            // ---- Fondo: tu fondo de pantalla difuminado (se sincroniza solo) ----
            Image {
                id: wall
                anchors.fill: parent
                source: "file:///etc/greetd/aurora/theme/wallpaper.jpg"
                sourceSize: Qt.size(win.width / 2, win.height / 2)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: false
                visible: status === Image.Ready
                opacity: visible ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 800 } }
                layer.enabled: true
                layer.effect: MultiEffect { blurEnabled: true; blurMax: 64; blur: 0.8; brightness: -0.15 }
            }

            // Si no hay fondo: manchas de color que flotan despacio
            Item {
                id: blobs
                visible: wall.status !== Image.Ready
                anchors.fill: parent
                layer.enabled: true
                layer.effect: MultiEffect {
                    blurEnabled: true
                    blurMax: 64
                    blur: 1.0
                }

                component Blob: Rectangle {
                    id: b
                    property real fx: 0.5
                    property real fy: 0.5
                    property real drift: 0.12
                    property int period: 22000
                    width: Math.min(win.width, win.height) * 0.75
                    height: width
                    radius: width / 2
                    opacity: 0.32
                    property real t: 0
                    x: win.width * (fx + Math.sin(t * 6.283) * drift) - width / 2
                    y: win.height * (fy + Math.cos(t * 6.283) * drift) - height / 2
                    NumberAnimation on t { from: 0; to: 1; duration: b.period; loops: Animation.Infinite }
                }

                Blob { color: Theme.accent; fx: 0.22; fy: 0.30; period: 26000 }
                Blob { color: Theme.blue;   fx: 0.78; fy: 0.35; period: 31000; drift: 0.1 }
                Blob { color: Theme.teal;   fx: 0.55; fy: 0.85; period: 23000; drift: 0.14; opacity: 0.22 }
            }

            // Velo oscuro para que el texto se lea bien
            Rectangle { anchors.fill: parent; color: Qt.rgba(0, 0, 0, 0.35) }

            // ---- Reloj ----
            ColumnLayout {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.12
                spacing: 0
                opacity: 0
                Component.onCompleted: opacity = 1
                Behavior on opacity { Anim { duration: 900 } }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatTime(clock.date, "HH:mm")
                    font.pixelSize: 120
                    font.weight: Font.Light
                }
                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: {
                        const s = clock.date.toLocaleDateString(shell.locale, "dddd, d 'de' MMMM")
                        return s.charAt(0).toUpperCase() + s.slice(1)
                    }
                    color: Theme.subtext
                    font.pixelSize: 20
                }
            }

            // ---- Tarjeta de inicio de sesión ----
            ColumnLayout {
                id: card
                visible: win.primary
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height * 0.52 + slide
                spacing: 14
                property real slide: 40
                opacity: 0
                Component.onCompleted: { slide = 0; opacity = 1 }
                Behavior on slide { Anim { duration: 900; easing.bezierCurve: Theme.expressive } }
                Behavior on opacity { Anim { duration: 700 } }

                // Avatar con la inicial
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
                        text: (shell.realName || shell.user || "?").charAt(0).toUpperCase()
                        color: Theme.crust
                        font.pixelSize: 46
                        font.weight: Font.Bold
                    }
                    // Anillo que gira mientras se comprueba la contraseña
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width + 14; height: width; radius: width / 2
                        color: "transparent"
                        border.width: 3
                        border.color: Theme.accent
                        opacity: shell.busy ? 0.9 : 0
                        Behavior on opacity { Anim {} }
                        SequentialAnimation on scale {
                            running: shell.busy
                            loops: Animation.Infinite
                            NumberAnimation { to: 1.08; duration: 600; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1.0; duration: 600; easing.type: Easing.InOutSine }
                        }
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    text: shell.realName || shell.user
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                }

                // Campo de contraseña con puntos animados
                Rectangle {
                    id: field
                    Layout.alignment: Qt.AlignHCenter
                    Layout.topMargin: 6
                    width: 340; height: 52
                    radius: 26
                    color: Qt.rgba(0.12, 0.12, 0.18, 0.85)
                    border.width: 1
                    border.color: shell.status ? Theme.red : pw.activeFocus ? Qt.rgba(0.8, 0.65, 0.97, 0.6) : Theme.border
                    Behavior on border.color { CAnim {} }

                    // Sacudida al fallar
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
                        target: shell
                        function onFailuresChanged() { shake.restart(); pw.text = ""; pw.forceActiveFocus() }
                    }

                    TextField {
                        id: pw
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 56
                        background: null
                        color: "transparent"           // el texto real no se ve
                        selectionColor: "transparent"
                        selectedTextColor: "transparent"
                        cursorVisible: false
                        cursorDelegate: Item {}
                        echoMode: TextInput.Password
                        enabled: !shell.busy
                        focus: win.primary
                        font.pixelSize: 16
                        Component.onCompleted: if (win.primary) forceActiveFocus()
                        onTextChanged: if (text.length > 0) shell.status = ""
                        onAccepted: shell.login(text)
                        Keys.onEscapePressed: { if (shell.preview) Qt.quit(); else text = "" }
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

                    // Botón de entrar
                    MouseArea {
                        id: go
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40; height: 40
                        cursorShape: Qt.PointingHandCursor
                        hoverEnabled: true
                        onClicked: shell.login(pw.text)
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
                            text: Icons.chevron
                            color: pw.text.length > 0 ? Theme.crust : Theme.overlay
                            font.pixelSize: 20
                            visible: !shell.busy
                        }
                        Icon {
                            anchors.centerIn: parent
                            visible: shell.busy
                            text: Icons.refresh
                            color: Theme.crust
                            RotationAnimation on rotation {
                                running: shell.busy
                                loops: Animation.Infinite
                                from: 0; to: 360; duration: 800
                            }
                        }
                    }
                }

                StyledText {
                    Layout.alignment: Qt.AlignHCenter
                    Layout.preferredHeight: 18
                    text: shell.status
                    color: Theme.red
                    font.pixelSize: 13
                    opacity: shell.status ? 1 : 0
                    Behavior on opacity { Anim {} }
                }
            }

            // ---- Abajo: sesión y energía ----
            RowLayout {
                visible: win.primary
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                anchors.margins: 28
                spacing: 8
                Icon { text: Icons.arch; color: Theme.accent; font.pixelSize: 18 }
                StyledText { text: "Hyprland"; color: Theme.subtext }
                StyledText {
                    visible: shell.preview
                    text: "· modo prueba (Esc para salir)"
                    color: Theme.overlay
                }
            }

            RowLayout {
                visible: win.primary
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 24
                spacing: 8
                IconButton { text: Icons.sleep;  implicitHeight: 42; size: 18; background: Qt.rgba(1, 1, 1, 0.06); onClicked: if (!shell.preview) Quickshell.execDetached(["systemctl", "suspend"]) }
                IconButton { text: Icons.reboot; implicitHeight: 42; size: 18; background: Qt.rgba(1, 1, 1, 0.06); onClicked: if (!shell.preview) Quickshell.execDetached(["systemctl", "reboot"]) }
                IconButton { text: Icons.power;  implicitHeight: 42; size: 18; color: Theme.red; background: Qt.rgba(1, 1, 1, 0.06); onClicked: if (!shell.preview) Quickshell.execDetached(["systemctl", "poweroff"]) }
            }
        }
    }
}
