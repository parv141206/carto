import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.components
import qs.settings

// DECOR: the hyprland decoration tree — borders, blur, shadow, opacity.
// Needs Extensions on; with it off the page dims and hyprland keeps glyph's
// shipped values. Dials are deliberately smaller than elsewhere: this page
// carries eleven of them and the stock 150 runs off a 1080p screen.
Column {
    id: root

    readonly property var r: Rules.store
    readonly property bool live: r.ext
    readonly property real d: 108

    spacing: 18
    enabled: live
    opacity: live ? 1 : 0.35
    Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    function push() { Theme.apply(); }

    // The palette, as hex, for the custom border swatches. Same colours the
    // rest of the shell draws with, so a custom border still belongs.
    // deduped: accent and red are the same Nothing red in most palettes, and
    // two identical chips just look like a mistake
    readonly property var swatches: [
        "#" + Theme.hex(Theme.bg), "#" + Theme.hex(Theme.s1), "#" + Theme.hex(Theme.s2),
        "#" + Theme.hex(Theme.s3), "#" + Theme.hex(Theme.mute), "#" + Theme.hex(Theme.grey),
        "#" + Theme.hex(Theme.fg), "#" + Theme.hex(Theme.accent), "#" + Theme.hex(Theme.red)
    ].filter((h, i, a) => a.indexOf(h) === i)

    // Anything outside the palette: hyprpicker returns the hex of whatever is
    // under the cursor. -b is required, not cosmetic: without it the output is
    // colourised with ANSI escapes and never matches the hex test below.
    // -q keeps its logs off stdout, -z drops the zoom lens.
    property string pickTarget: ""
    Process {
        id: eyedropper
        command: ["hyprpicker", "-f", "hex", "-b", "-q", "-z"]
        stdout: StdioCollector {
            onStreamFinished: {
                const hex = (text || "").trim();
                if (!/^#[0-9a-fA-F]{6}$/.test(hex) || !root.pickTarget) return;
                if (root.pickTarget === "active") root.r.borderActive = hex;
                else root.r.borderInactive = hex;
                root.push();
            }
        }
    }
    function eyedrop(which) { root.pickTarget = which; eyedropper.running = false; eyedropper.running = true; }

    Row {
        spacing: 24
        Pick {
            label: "border"
            opts: ["theme", "gradient", "custom"]
            cur: root.r.borderMode
            onPicked: i => { root.r.borderMode = i; root.push(); }
        }
        Toggle { width: 190; text: "blur xray";   on: root.r.blurXray;   onFlip: { root.r.blurXray = !root.r.blurXray; root.push(); } }
        Toggle { width: 190; text: "blur popups"; on: root.r.blurPopups; onFlip: { root.r.blurPopups = !root.r.blurPopups; root.push(); } }
    }

    // only custom borders use these
    Hue {
        visible: root.r.borderMode === 2
        label: "focused"
        opts: root.swatches
        cur: root.r.borderActive
        onPicked: hex => { root.r.borderActive = hex; root.push(); }
        onPickScreen: root.eyedrop("active")
    }

    Hue {
        visible: root.r.borderMode === 2
        label: "unfocused"
        opts: root.swatches
        cur: root.r.borderInactive
        onPicked: hex => { root.r.borderInactive = hex; root.push(); }
        onPickScreen: root.eyedrop("inactive")
    }

    Row {
        spacing: 24
        Dial { size: root.d; label: "blur size"; to: 20; n: 20; value: root.r.blurSize;   onMoved: v => { root.r.blurSize = v; root.push(); } }
        Dial { size: root.d; label: "passes";    to: 6;  n: 12; value: root.r.blurPasses; onMoved: v => { root.r.blurPasses = v; root.push(); } }
        Dial { size: root.d; label: "vibrancy";  to: 100; value: root.r.blurVibrancy; text: root.r.blurVibrancy + " %"; onMoved: v => { root.r.blurVibrancy = v; root.push(); } }
        Dial { size: root.d; label: "roundness"; from: 1; to: 8; n: 16; value: root.r.roundPower; onMoved: v => { root.r.roundPower = v; root.push(); } }
        Dial {
            size: root.d
            label: "angle"
            to: 360
            step: 15
            n: 24
            opacity: root.r.borderMode === 1 ? 1 : 0.25   // only gradients use it
            enabled: root.r.borderMode === 1
            value: root.r.gradAngle
            onMoved: v => { root.r.gradAngle = v; root.push(); }
            Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
        }
    }

    Row {
        spacing: 24
        Dial { size: root.d; label: "shadow";   to: 40; value: root.r.shadowRange; onMoved: v => { root.r.shadowRange = v; root.push(); } }
        Dial { size: root.d; label: "falloff";  from: 1; to: 8; n: 16; value: root.r.shadowPower; onMoved: v => { root.r.shadowPower = v; root.push(); } }
        Dial { size: root.d; label: "ws gaps";  to: 80; value: root.r.gapsWs; onMoved: v => { root.r.gapsWs = v; root.push(); } }
        Dial { size: root.d; label: "active";   from: 20; to: 100; value: root.r.opacityActive;   text: root.r.opacityActive + " %";   onMoved: v => { root.r.opacityActive = v; root.push(); } }
        Dial { size: root.d; label: "inactive"; from: 20; to: 100; value: root.r.opacityInactive; text: root.r.opacityInactive + " %"; onMoved: v => { root.r.opacityInactive = v; root.push(); } }
        Dial { size: root.d; label: "dim";      to: 100; value: root.r.dimInactive; text: root.r.dimInactive + " %"; onMoved: v => { root.r.dimInactive = v; root.push(); } }
    }

    Reset {
        text: "reset decor"
        dirty: Rules.rev >= 0 && Rules.extDirty("decor")
        onHit: Rules.resetExt("decor")
    }
}
