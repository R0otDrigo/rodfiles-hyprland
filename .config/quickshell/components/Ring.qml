import QtQuick
import QtQuick.Shapes
import qs.config

// Anillo de progreso animado con icono y valor en el centro
Item {
    id: root
    property real value: 0          // 0..1
    property color color: Theme.accent
    property string icon: ""
    property string label: ""
    property string text: Math.round(value * 100) + "%"
    property bool dim: false
    property real thickness: 7
    implicitWidth: 76
    implicitHeight: 76 + 22

    property real shown: value
    Behavior on shown { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }

    Item {
        id: dial
        anchors.horizontalCenter: parent.horizontalCenter
        width: 76; height: 76

        Shape {
            anchors.fill: parent
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.surface0
                strokeWidth: root.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: dial.width / 2; centerY: dial.height / 2
                    radiusX: dial.width / 2 - root.thickness; radiusY: radiusX
                    startAngle: 135; sweepAngle: 270
                }
            }
            ShapePath {
                strokeColor: root.dim ? Theme.surface2 : root.color
                strokeWidth: root.thickness
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc {
                    centerX: dial.width / 2; centerY: dial.height / 2
                    radiusX: dial.width / 2 - root.thickness; radiusY: radiusX
                    startAngle: 135; sweepAngle: Math.max(0.5, 270 * Math.min(1, root.shown))
                }
            }
        }
        Column {
            anchors.centerIn: parent
            spacing: -2
            Icon {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.icon
                color: root.dim ? Theme.overlay : root.color
                font.pixelSize: 16
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.text
                font.pixelSize: 13
                font.weight: Font.Bold
                color: root.dim ? Theme.overlay : Theme.text
            }
        }
    }
    StyledText {
        anchors.top: dial.bottom
        anchors.topMargin: 2
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: Theme.subtext
        font.pixelSize: 11
        font.weight: Font.DemiBold
    }
}
