import QtQuick
import qs
import qs.components
import qs.settings

// MOTION: the easing curve, how fast it runs, and how workspaces change over.
// Needs Extensions on, and motion itself on (WINDOWS section).
Column {
    id: root

    readonly property var r: Rules.store
    readonly property bool live: r.ext && Rules.moving
    spacing: 24
    enabled: live
    opacity: live ? 1 : 0.35
    Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    Pick {
        label: "curve"
        opts: Rules.curves.map(c => c.name)
        cur: root.r.animCurve
        onPicked: i => { root.r.animCurve = i; Rules.anim(); }
    }

    Lb { color: Theme.grey; px: 12; text: Rules.curves[root.r.animCurve]?.what ?? "" }

    Pick {
        label: "workspace"
        opts: Rules.wsStyles.map(w => w.name)
        cur: root.r.wsStyle
        onPicked: i => { root.r.wsStyle = i; Rules.anim(); }
    }

    Lb { color: Theme.grey; px: 12; text: Rules.wsStyles[root.r.wsStyle]?.what ?? "" }

    Dial {
        label: "speed"
        from: 20
        to: 300
        step: 10
        value: root.r.animSpeed
        text: root.r.animSpeed + " %"
        onMoved: v => { root.r.animSpeed = v; Rules.anim(); }
    }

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
            : "higher is faster. ultra and game modes still override all of this."
    }
}
