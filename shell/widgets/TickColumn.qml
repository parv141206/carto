import QtQuick
import ".."

// =============================================================================
// TICK COLUMN — stacks frame controls so each one centres on a ruler tick.
//
// The micro-grid ticks drawn by RulerTicks sit every `pitch` pixels down the
// inner viewport. A plain Column with a fixed `spacing` only lines its FIRST
// item up with a tick; everything below drifts further out of register with
// each item. This gives each child its own run of whole ticks, so every
// control stays locked to the ruler however tall it is.
//
// The layout is done imperatively rather than through bindings: `children` is
// not a change-notifying property in QML, so a binding that walks it is
// evaluated once with zero-sized children and never corrects itself.
// =============================================================================
Item {
    id: tickColumn

    // Distance between two micro-grid ticks.
    property real pitch: 0
    // "top": the first child centres on tick `startTick`, counting down.
    // "bottom": the last child centres on the final tick, counting up.
    property string anchorEdge: "top"
    // Tick index the run begins at when anchored to the top.
    property int startTick: 1
    // Total ticks down the inner viewport (rows x subdivisions).
    property int totalTicks: 1

    function childHeight(item) {
        var h = item.implicitHeight > 0 ? item.implicitHeight : item.height;
        return h > 0 ? h : 0;
    }

    function relayout() {
        if (pitch <= 0 || totalTicks <= 0)
            return ;

        // Visible children, and how many whole ticks each one needs.
        var kids = [];
        var spans = [];
        var total = 0;
        for (var i = 0; i < children.length; i++) {
            var kid = children[i];
            if (!kid.visible)
                continue;

            var span = Math.max(1, Math.ceil((childHeight(kid) - 0.5) / pitch));
            kids.push(kid);
            spans.push(span);
            total += span;
        }
        if (kids.length === 0)
            return ;

        // Bottom-anchored runs start late enough that the last child lands on
        // the final tick.
        var tick = anchorEdge === "bottom" ? Math.max(0, totalTicks - total) : startTick;
        for (var k = 0; k < kids.length; k++) {
            var item = kids[k];
            var h = childHeight(item);
            // Centre the child ON a tick, matching the workspace seals, which
            // sit at y = n * pitch. A single-tick child lands exactly on its
            // tick; a taller one centres on the middle tick of its own run.
            var centre = (tick + ((spans[k] - 1) / 2)) * pitch;
            item.x = Math.round((width - item.width) / 2);
            item.y = Math.round(centre - (h / 2));
            tick += spans[k];
        }
    }

    // Children settle their sizes over several frames; coalesce the passes.
    function scheduleRelayout() {
        relayoutTimer.restart();
    }

    onPitchChanged: scheduleRelayout()
    onWidthChanged: scheduleRelayout()
    onHeightChanged: scheduleRelayout()
    onTotalTicksChanged: scheduleRelayout()
    onStartTickChanged: scheduleRelayout()
    onAnchorEdgeChanged: scheduleRelayout()
    onChildrenChanged: {
        // Re-run whenever a child resizes or is shown/hidden, which `children`
        // alone would never tell us about.
        for (var i = 0; i < children.length; i++) {
            var kid = children[i];
            if (kid.implicitHeightChanged)
                kid.implicitHeightChanged.connect(scheduleRelayout);

            if (kid.heightChanged)
                kid.heightChanged.connect(scheduleRelayout);

            if (kid.visibleChanged)
                kid.visibleChanged.connect(scheduleRelayout);

        }
        scheduleRelayout();
    }
    Component.onCompleted: scheduleRelayout()

    Timer {
        id: relayoutTimer

        interval: 1
        repeat: false
        onTriggered: tickColumn.relayout()
    }

}
