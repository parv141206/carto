import QtQuick
import ".."

Canvas {
    id: rulerCanvas

    property string orientation: "horizontal" // "horizontal" or "vertical"
    property string edge: "bottom" // "top", "bottom", "left", "right"

    Connections {
        target: Theme
        function onInkSecondaryChanged() { rulerCanvas.requestPaint(); }
        function onInkMutedChanged() { rulerCanvas.requestPaint(); }
        function onDarkModeChanged() { rulerCanvas.requestPaint(); }
        function onCellWidthChanged() { rulerCanvas.requestPaint(); }
        function onCellHeightChanged() { rulerCanvas.requestPaint(); }
        function onFrameThicknessChanged() { rulerCanvas.requestPaint(); }
    }

    onPaint: {
        var ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);

        ctx.strokeStyle = Theme.inkSecondary;
        var cellW = Theme.cellWidth;
        var cellH = Theme.cellHeight;
        var subDiv = Theme.microSubdivisions; // 4

        ctx.lineWidth = 1.0;
        ctx.beginPath();

        if (orientation === "horizontal") {
            var baseY = (edge === "bottom") ? height : 0;
            var dir = (edge === "bottom") ? -1 : 1;
            var cols = Theme.gridColumns; // 16
            var subW = cellW / subDiv;

            for (var c = 0; c <= cols; c++) {
                var majorX = Math.round(c * cellW) + 0.5;

                // Major tick aligned exactly with the grid line (pure vertical stroke '|')
                ctx.moveTo(majorX, baseY);
                ctx.lineTo(majorX, baseY + (dir * 9));

                // Sub-ticks between major ticks (aligned with micro-grid lines)
                if (c < cols) {
                    for (var s = 1; s < subDiv; s++) {
                        var subX = Math.round((c * cellW) + (s * subW)) + 0.5;
                        var tickH = (s === 2) ? 6 : 3;
                        ctx.moveTo(subX, baseY);
                        ctx.lineTo(subX, baseY + (dir * tickH));
                    }
                }
            }
            ctx.stroke();

        } else { // vertical
            var baseX = (edge === "right") ? width : 0;
            var vdir = (edge === "right") ? -1 : 1;
            var rows = Theme.gridRows; // 9
            var subH = cellH / subDiv;

            for (var r = 0; r <= rows; r++) {
                var majorY = Math.round(r * cellH) + 0.5;

                // Major tick aligned exactly with the grid line (pure horizontal stroke '-')
                ctx.moveTo(baseX, majorY);
                ctx.lineTo(baseX + (vdir * 9), majorY);

                // Sub-ticks
                if (r < rows) {
                    for (var sr = 1; sr < subDiv; sr++) {
                        var subY = Math.round((r * cellH) + (sr * subH)) + 0.5;
                        var vTickLen = (sr === 2) ? 6 : 3;
                        ctx.moveTo(baseX, subY);
                        ctx.lineTo(baseX + (vdir * vTickLen), subY);
                    }
                }
            }
            ctx.stroke();
        }
    }
}
