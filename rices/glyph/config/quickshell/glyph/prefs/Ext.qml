import QtQuick
import qs
import qs.components
import qs.settings

// EXTENSIONS: the master switch for everything this fork adds, plus the GTK
// colour bridge. Off, every applier falls back to the values upstream Glyph
// ships and the rice looks exactly as it did before.
Column {
    id: root

    readonly property var r: Rules.store
    spacing: 28

    Toggle {
        width: 300
        text: "extensions"
        on: root.r.ext
        onFlip: {
            root.r.ext = !root.r.ext;
            Theme.apply();      // borders, blur, shadow, opacity, gaps
            Rules.anim();       // curves and the workspace transition
            Rules.gtk();        // gtk 2/3/4
        }
    }

    Lb {
        width: 620
        wrapMode: Text.WordWrap
        color: Theme.grey
        px: 12
        text: root.r.ext
            ? "decor and motion are yours. turn this off to get the shipped look back — nothing is lost, the values stay."
            : "off: everything below is ignored and hyprland runs glyph's own values."
    }

    Toggle {
        width: 300
        text: "bar peek"
        on: root.r.barPeek
        enabled: root.r.ext
        opacity: root.r.ext ? 1 : 0.35
        onFlip: root.r.barPeek = !root.r.barPeek
        Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
    }

    Lb {
        width: 620
        wrapMode: Text.WordWrap
        color: Theme.grey
        px: 12
        text: "super+shift+f · bar slides away and windows take its space back. hovering the edge floats it over them. window gaps are untouched."
    }

    Item { width: 1; height: 8 }

    Pick {
        label: "gtk colours"
        opts: Rules.gtkModes.map(m => m.name)
        cur: root.r.ext ? root.r.gtkMode : -1
        enabled: root.r.ext
        opacity: root.r.ext ? 1 : 0.35
        onPicked: i => { root.r.gtkMode = i; Rules.gtk(); }
        Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
    }

    Lb {
        width: 620
        wrapMode: Text.WordWrap
        color: Theme.grey
        px: 12
        text: Rules.gtkModes[root.r.gtkMode]?.what ?? ""
    }

    Row {
        spacing: 14
        Reset {
            text: "reset gtk"
            dirty: Rules.rev >= 0 && Rules.extDirty("gtk")
            onHit: Rules.resetExt("gtk")
        }
        Reset {
            text: "reset everything"
            dirty: Rules.rev >= 0 && (Rules.extDirty("decor") || Rules.extDirty("motion")
                || Rules.extDirty("windows") || Rules.extDirty("gtk"))
            onHit: Rules.resetExtAll()
        }
    }

    Lb {
        width: 620
        wrapMode: Text.WordWrap
        color: Theme.mute
        px: 11
        text: "gtk files are shared with carto — whichever rice started last owns them."
    }
}
