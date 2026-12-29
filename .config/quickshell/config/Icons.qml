pragma Singleton
import QtQuick
import Quickshell

// Iconos de la fuente Nerd Font (Material Design)
Singleton {
    function c(cp) { return String.fromCodePoint(cp) }

    readonly property string arch:        c(0xF303)
    readonly property string bell:        c(0xF009A)
    readonly property string bellOff:     c(0xF009B)
    readonly property string bellRing:    c(0xF009E)
    readonly property string bluetooth:   c(0xF00AF)
    readonly property string bluetoothOff:c(0xF00B2)
    readonly property string bluetoothOn: c(0xF00B1)
    readonly property string ethernet:    c(0xF0200)
    readonly property string wifiOff:     c(0xF05AA)
    readonly property string lock:        c(0xF033E)
    readonly property string check:       c(0xF012C)
    readonly property string close:       c(0xF0156)
    readonly property string chevron:     c(0xF0142)
    readonly property string chevronLeft: c(0xF0141)
    readonly property string refresh:     c(0xF0450)
    readonly property string mic:         c(0xF036C)
    readonly property string micOff:      c(0xF036D)
    readonly property string camera:      c(0xF0567)
    readonly property string window:      c(0xF08C6)
    readonly property string batteryHeart: c(0xF120F)
    readonly property string batteryCharge: c(0xF0084)
    readonly property string power:       c(0xF0425)
    readonly property string reboot:      c(0xF0709)
    readonly property string sleep:       c(0xF04B2)
    readonly property string logout:      c(0xF0343)
    readonly property string play:        c(0xF040A)
    readonly property string pause:       c(0xF03E4)
    readonly property string next:        c(0xF04AD)
    readonly property string prev:        c(0xF04AE)
    readonly property string music:       c(0xF075A)
    readonly property string perf:        c(0xF04C5)
    readonly property string balanced:    c(0xF05D1)
    readonly property string saver:       c(0xF032A)
    readonly property string charging:    c(0xF0084)
    readonly property string batteryAlert:c(0xF0083)
    readonly property string calendar:    c(0xF00ED)
    readonly property string search:      c(0xF0349)
    readonly property string apps:        c(0xF003B)
    readonly property string folder:      c(0xF024B)
    readonly property string image:       c(0xF02E9)
    readonly property string cpu:         c(0xF035B)
    readonly property string ram:         c(0xF061A)
    readonly property string gpu:         c(0xF08AE)
    readonly property string temp:        c(0xF050F)
    readonly property string disk:        c(0xF02CA)
    readonly property string down:        c(0xF01DA)
    readonly property string up:          c(0xF0552)
    readonly property string bolt:        c(0xF0241)

    function volume(v, muted) {
        if (muted || v <= 0.005) return c(0xF0581)
        if (v < 0.34) return c(0xF057F)
        if (v < 0.67) return c(0xF0580)
        return c(0xF057E)
    }

    function brightness(v) {
        if (v < 0.34) return c(0xF00DE)
        if (v < 0.67) return c(0xF00DF)
        return c(0xF00E0)
    }

    function wifi(signal) {
        if (signal < 25) return c(0xF091F)
        if (signal < 50) return c(0xF0922)
        if (signal < 75) return c(0xF0925)
        return c(0xF0928)
    }

    function battery(level, isCharging) {
        if (isCharging) return charging
        const steps = [0xF008E, 0xF007A, 0xF007B, 0xF007C, 0xF007D, 0xF007E,
                       0xF007F, 0xF0080, 0xF0081, 0xF0082, 0xF0079]
        return c(steps[Math.max(0, Math.min(10, Math.round(level * 10)))])
    }

    function profile(p) {
        if (p === "performance") return perf
        if (p === "power-saver") return saver
        return balanced
    }
}
