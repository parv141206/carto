import QtQuick
import qs
import qs.components
import qs.settings

// DECOR: the hyprland decoration tree — borders, blur, shadow, opacity.
// Everything here needs Extensions on; with it off the page dims and hyprland
// keeps glyph's shipped values.
Column {
    id: root

    readonly property var r: Rules.store
    readonly property bool live: r.ext
    spacing: 24
    enabled: live
    opacity: live ? 1 : 0.35
    Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    function push() { Theme.apply(); }

    Row {
        spacing: 28
        Pick {
            label: "border"
            opts: ["theme", "gradient", "custom"]
            cur: root.r.borderMode
            onPicked: i => { root.r.borderMode = i; root.push(); }
        }
        Dial {
            label: "angle"
            to: 360
            step: 15
            n: 24
            visible: root.r.borderMode === 1
            value: root.r.gradAngle
            onMoved: v => { root.r.gradAngle = v; root.push(); }
        }
    }

    Row {
        spacing: 28
        Dial { label: "blur size";   to: 20; n: 20; value: root.r.blurSize;   onMoved: v => { root.r.blurSize = v; root.push(); } }
        Dial { label: "passes";      to: 6;  n: 12; value: root.r.blurPasses; onMoved: v => { root.r.blurPasses = v; root.push(); } }
        Dial { label: "vibrancy";    to: 100;       value: root.r.blurVibrancy; text: root.r.blurVibrancy + " %"; onMoved: v => { root.r.blurVibrancy = v; root.push(); } }
        Dial { label: "roundness";   from: 1; to: 8; n: 16; value: root.r.roundPower; onMoved: v => { root.r.roundPower = v; root.push(); } }
    }

    Row {
        spacing: 14
        Toggle { width: 200; text: "blur xray";   on: root.r.blurXray;  onFlip: { root.r.blurXray = !root.r.blurXray; root.push(); } }
        Toggle { width: 200; text: "blur popups"; on: root.r.blurPopups; onFlip: { root.r.blurPopups = !root.r.blurPopups; root.push(); } }
    }

    Row {
        spacing: 28
        Dial { label: "shadow";    to: 40; value: root.r.shadowRange; onMoved: v => { root.r.shadowRange = v; root.push(); } }
        Dial { label: "falloff";   from: 1; to: 8; n: 16; value: root.r.shadowPower; onMoved: v => { root.r.shadowPower = v; root.push(); } }
        Dial { label: "ws gaps";   to: 80; value: root.r.gapsWs; onMoved: v => { root.r.gapsWs = v; root.push(); } }
    }

    Row {
        spacing: 28
        Reset {
            text: "reset decor"
            dirty: Rules.rev >= 0 && Rules.extDirty("decor")
            onHit: Rules.resetExt("decor")
        }
    }

    Row {
        spacing: 28
        Dial { label: "active";   from: 20; to: 100; value: root.r.opacityActive;   text: root.r.opacityActive + " %";   onMoved: v => { root.r.opacityActive = v; root.push(); } }
        Dial { label: "inactive"; from: 20; to: 100; value: root.r.opacityInactive; text: root.r.opacityInactive + " %"; onMoved: v => { root.r.opacityInactive = v; root.push(); } }
        Dial { label: "dim";      to: 100;           value: root.r.dimInactive;     text: root.r.dimInactive + " %";     onMoved: v => { root.r.dimInactive = v; root.push(); } }
    }
}
