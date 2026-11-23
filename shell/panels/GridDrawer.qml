import QtQuick
import ".."

// =============================================================================
// GRID DRAWER — a flyout that snaps to the inner chart grid.
//
// Sizes itself to an integer number of macro cells and positions itself on an
// integer cell boundary of the INNER workspace (screen minus the frame on all
// four sides), so it always terminates flush against a grid division line
// (AGENTS.md section 4).
//
// Contents are loaded on first open and unloaded once the close animation has
// finished, so an idle shell runs no drawer timers, processes or map engines.
// =============================================================================
Loader {
    id: drawer

    // Theme.activeDrawer value that opens this drawer.
    property string drawerId: ""
    // Span in macro cells.
    property int cols: 3
    property int rows: 3
    // Cell offset from the inner origin. Ignored on an axis that is anchored.
    property int col: 0
    property int row: 0
    // Anchor flush to the right / bottom margin instead of using col / row.
    property bool anchorRight: false
    property bool anchorBottom: false
    // Fill the whole inner viewport, ignoring cols / rows / col / row.
    property bool fillViewport: false
    property real collapsedScale: 0.05
    property int openDuration: 220

    readonly property bool shown: drawerId !== "" && Theme.activeDrawer === drawerId
    // Kept true through the close animation so the drawer can fade out.
    property bool retained: false

    readonly property real originX: Theme.frameThickness
    readonly property real originY: Theme.frameThickness
    readonly property real innerW: Math.max(0, (parent ? parent.width : 0) - (2 * Theme.frameThickness))
    readonly property real innerH: Math.max(0, (parent ? parent.height : 0) - (2 * Theme.frameThickness))
    readonly property real cellW: Theme.gridColumns > 0 ? innerW / Theme.gridColumns : 0
    readonly property real cellH: Theme.gridRows > 0 ? innerH / Theme.gridRows : 0

    // Clamp so an oversized drawer still lands inside the viewport.
    readonly property int spanCols: Math.max(1, Math.min(cols, Theme.gridColumns))
    readonly property int spanRows: Math.max(1, Math.min(rows, Theme.gridRows))
    readonly property int placedCol: anchorRight ? (Theme.gridColumns - spanCols) : Math.max(0, Math.min(col, Theme.gridColumns - spanCols))
    readonly property int placedRow: anchorBottom ? (Theme.gridRows - spanRows) : Math.max(0, Math.min(row, Theme.gridRows - spanRows))

    active: shown || retained
    width: fillViewport ? innerW : Math.round(spanCols * cellW)
    height: fillViewport ? innerH : Math.round(spanRows * cellH)
    x: fillViewport ? originX : Math.round(originX + (placedCol * cellW))
    y: fillViewport ? originY : Math.round(originY + (placedRow * cellH))
    visible: shown || retained
    scale: shown ? 1 : collapsedScale
    opacity: shown ? 1 : 0
    onShownChanged: {
        if (shown) {
            retainTimer.stop();
            retained = true;
            // Opt-in hook: a drawer may define `function drawerOpened()` to
            // refresh itself (rescan Wi-Fi, focus a search field, ...).
            if (item && item.drawerOpened)
                item.drawerOpened();

        } else {
            retainTimer.restart();
        }
    }

    Timer {
        id: retainTimer

        interval: drawer.openDuration + 60
        repeat: false
        onTriggered: drawer.retained = false
    }

    Behavior on scale {
        NumberAnimation {
            duration: drawer.openDuration
            easing.type: Easing.OutCubic
        }

    }

    Behavior on opacity {
        NumberAnimation {
            duration: Math.round(drawer.openDuration * 0.82)
        }

    }

}
