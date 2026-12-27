pragma Singleton
import QtQuick
import Quickshell

Singleton {
    SystemClock { id: clock; precision: SystemClock.Seconds }

    readonly property date now: clock.date ?? new Date()
    readonly property var locale: Qt.locale("es_ES")
    readonly property string time: Qt.formatTime(now, "HH:mm")
    readonly property string shortDate: now.toLocaleDateString(locale, "ddd d MMM")
    readonly property string longDate: now.toLocaleDateString(locale, "dddd, d 'de' MMMM")
}
