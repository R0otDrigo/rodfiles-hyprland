import QtQuick
import qs.config

Text {
    color: Theme.text
    font.family: Theme.iconFont
    font.pixelSize: 16
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    Behavior on color { CAnim {} }
}
