import QtQuick
import QtQuick.Shapes
import qs.config

// Gráfico de línea pequeño con relleno degradado
Item {
    id: root
    property var values: []
    property real max: 0            // 0 = automático
    property color color: Theme.accent
    readonly property real peak: max > 0 ? max : Math.max(1e-9, ...values, 0)

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        visible: root.values.length > 1
        ShapePath {
            strokeWidth: 0
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: 0; y2: root.height
                GradientStop { position: 0; color: Qt.alpha(root.color, 0.35) }
                GradientStop { position: 1; color: Qt.alpha(root.color, 0) }
            }
            PathPolyline { path: area.points }
        }
        ShapePath {
            strokeWidth: 2
            strokeColor: root.color
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap
            PathPolyline { path: line.points }
        }
    }
    QtObject {
        id: line
        readonly property var points: {
            const n = root.values.length, pts = []
            for (let i = 0; i < n; i++)
                pts.push(Qt.point(root.width * i / 39 + root.width * (40 - n) / 39,
                                  root.height - 2 - (root.height - 4) * Math.min(1, root.values[i] / root.peak)))
            return pts
        }
    }
    QtObject {
        id: area
        readonly property var points: {
            const p = line.points.slice()
            if (p.length < 2) return p
            p.push(Qt.point(p[p.length - 1].x, root.height))
            p.push(Qt.point(p[0].x, root.height))
            return p
        }
    }
}
