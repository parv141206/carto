import QtQuick
import qs
import qs.components
import qs.settings

// MOTION: presets first, because curve, speed and the workspace transition
// only read well together. The three dials below tune a preset by hand; doing
// so drops the preset pill to "no selection", which is the honest state.
// Needs Extensions on, and motion itself on (WINDOWS section).
Column {
    id: root

    readonly property var r: Rules.store
    readonly property bool live: r.ext && Rules.moving

    spacing: 20
    enabled: live
    opacity: live ? 1 : 0.35
    Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    Pick {
        label: "preset"
        seg: 116
        opts: Rules.animPresets.map(p => p.name)
        cur: Rules.rev >= 0 ? Rules.presetIndex() : -1
        onPicked: i => Rules.applyPreset(i)
    }

    Lb {
        color: Theme.grey
        px: 12
        text: {
            const i = Rules.rev >= 0 ? Rules.presetIndex() : -1;
            return i < 0 ? "tuned by hand" : (Rules.animPresets[i]?.what ?? "");
        }
    }

    Row {
        spacing: 24
        Pick {
            label: "curve"
            seg: 96
            opts: Rules.curves.map(c => c.name)
            cur: root.r.animCurve
            onPicked: i => { root.r.animCurve = i; Rules.anim(); }
        }
        Dial {
            size: 108
            label: "speed"
            from: 20
            to: 300
            step: 5
            value: root.r.animSpeed
            text: root.r.animSpeed + " %"
            onMoved: v => { root.r.animSpeed = v; Rules.anim(); }
        }
    }

    Pick {
        label: "workspace"
        seg: 116
        opts: Rules.wsStyles.map(w => w.name)
        cur: root.r.wsStyle
        onPicked: i => { root.r.wsStyle = i; Rules.anim(); }
    }

    Lb { color: Theme.grey; px: 12; text: Rules.wsStyles[root.r.wsStyle]?.what ?? "" }

    Reset {
        text: "reset motion"
        dirty: Rules.rev >= 0 && Rules.extDirty("motion")
        onHit: Rules.resetExt("motion")
    }

    Lb {
        width: 620
        wrapMode: Text.WordWrap
        color: Theme.mute
        px: 11
        text: root.r.ext && !Rules.moving
            ? "motion is off in WINDOWS — nothing animates until it is back on."
            : "the swipe follows the workspace style. ultra and game still override all of this."
    }
}
