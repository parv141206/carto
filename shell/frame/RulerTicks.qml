import QtQuick
import ".."

// =============================================================================
// RULER TICKS — drafting calibration marks along a frame edge.
//
// The canvas derives its cell pitch from its OWN extent, so it is correct as
// long as the caller sizes it to the inner viewport (screen minus the frame on
// both ends of that axis). It does not read Theme.cellWidth/cellHeight, which
// would silently drift if the canvas were inset differently.
// =============================================================================
Canvas {
    id: rulerCanvas

    // "horizontal" or "vertical"
    property string orientation: "horizontal"
    // Which edge the ticks grow away from: "top", "bottom", "left", "right"
    property string edge: "bottom"
    property int majorLength: 9
    property int midLength: 6
    property int minorLength: 3

    readonly property int divisions: orientation === "horizontal" ? Theme.gridColumns : Theme.gridRows
    readonly property real pitch: divisions > 0 ? ((orientation === "horizontal" ? width : height) / divisions) : 0

    renderStrategy: Canvas.Cooperative
    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        if (pitch <= 0)
            return ;

        var subDiv = Math.max(1, Theme.microSubdivisions);
        var subPitch = pitch / subDiv;
        var halfway = subDiv / 2;
        ctx.strokeStyle = Theme.inkSecondary;
        ctx.lineWidth = 1;
        ctx.beginPath();
        if (orientation === "horizontal") {
            var baseY = (edge === "bottom") ? height : 0;
            var dirY = (edge === "bottom") ? -1 : 1;
            for (var c = 0; c <= divisions; c++) {
                // Major tick, exactly on a macro grid line.
                var majorX = Math.round(c * pitch) + 0.5;
                ctx.moveTo(majorX, baseY);
                ctx.lineTo(majorX, baseY + (dirY * majorLength));
                if (c === divisions)
                    continue;

                // Micro ticks, on the micro-grid lines.
                for (var s = 1; s < subDiv; s++) {
                    var subX = Math.round((c * pitch) + (s * subPitch)) + 0.5;
                    var len = (s === halfway) ? midLength : minorLength;
                    ctx.moveTo(subX, baseY);
                    ctx.lineTo(subX, baseY + (dirY * len));
                }
            }
        } else {
            var baseX = (edge === "right") ? width : 0;
            var dirX = (edge === "right") ? -1 : 1;
            for (var r = 0; r <= divisions; r++) {
                var majorY = Math.round(r * pitch) + 0.5;
                ctx.moveTo(baseX, majorY);
                ctx.lineTo(baseX + (dirX * majorLength), majorY);
                if (r === divisions)
                    continue;

                for (var sr = 1; sr < subDiv; sr++) {
                    var subY = Math.round((r * pitch) + (sr * subPitch)) + 0.5;
                    var vlen = (sr === halfway) ? midLength : minorLength;
                    ctx.moveTo(baseX, subY);
                    ctx.lineTo(baseX + (dirX * vlen), subY);
                }
            }
        }
        ctx.stroke();
    }

    Connections {
        function onInkSecondaryChanged() {
            rulerCanvas.requestPaint();
        }

        function onMicroSubdivisionsChanged() {
            rulerCanvas.requestPaint();
        }

        function onGridColumnsChanged() {
            rulerCanvas.requestPaint();
        }

        function onGridRowsChanged() {
            rulerCanvas.requestPaint();
        }

        target: Theme
    }

}
