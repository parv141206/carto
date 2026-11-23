import "./map"
import QtQuick
import Quickshell
import Quickshell.Wayland

// =============================================================================
// BACKGROUND CANVAS — the drafting table surface.
//
// Paper / wallpaper / world map, then the procedurally ruled chart grid. The
// grid is ruled into the INNER viewport only (screen minus the frame on all
// four sides), which is the same geometry the drawers and rulers snap to.
// =============================================================================
PanelWindow {
    id: bgWindow

    // Inner drafting viewport.
    readonly property real originX: Theme.frameThickness
    readonly property real originY: Theme.frameThickness
    readonly property real innerW: Math.max(0, width - (2 * Theme.frameThickness))
    readonly property real innerH: Math.max(0, height - (2 * Theme.frameThickness))

    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.exclusiveZone: -1
    color: "transparent"
    // One canvas exists per screen, so only the focused one publishes its size
    // into the shared Theme state — otherwise two screens of different sizes
    // would overwrite each other's grid maths every frame.
    readonly property bool isPrimary: !screen || !Quickshell.screens || Quickshell.screens.length === 0 || screen === Quickshell.screens[0]

    function publishGeometry() {
        if (!isPrimary)
            return ;

        if (width > 0)
            Theme.screenWidth = width;

        if (height > 0)
            Theme.screenHeight = height;

    }

    onWidthChanged: publishGeometry()
    onHeightChanged: publishGeometry()
    onIsPrimaryChanged: publishGeometry()

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Base paper, always present so nothing ever shows through.
    Rectangle {
        anchors.fill: parent
        color: Theme.paperBase
    }

    // Custom image wallpaper (when one is selected and the map is off).
    Image {
        id: customWallpaperImage

        anchors.fill: parent
        source: Theme.wallpaperPath !== "" ? ("file://" + Theme.wallpaperPath) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        opacity: Theme.wallpaperOpacity
        visible: !Theme.showWorldMap && Theme.wallpaperPath !== "" && status === Image.Ready
    }

    // Tiled paper texture. textureRoughness drives how pronounced the fibre is.
    Image {
        id: parchmentTile

        anchors.fill: parent
        source: Theme.texturePath
        fillMode: Image.Tile
        opacity: Math.max(0, Math.min(1, Theme.textureRoughness * (Theme.darkMode ? 0.55 : 0.66)))
        visible: !Theme.showWorldMap && opacity > 0
    }

    // ================= REALTIME INTERACTIVE WORLD MAP WALLPAPER =============
    Item {
        id: mapWrapper

        visible: Theme.showWorldMap
        clip: true
        z: 1

        anchors {
            fill: parent
            margins: Theme.frameThickness
        }

        // WorldMapWallpaper is a plain Item with no implicit size: without an
        // explicit fill it renders at 0 x 0 and the map never appears.
        WorldMapWallpaper {
            id: worldMap

            anchors.fill: parent
        }

    }

    // ================= PROCEDURAL CHART GRID ================================
    Canvas {
        id: chartCanvas

        anchors.fill: parent
        z: 2
        renderStrategy: Canvas.Cooperative
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            var xMargin = bgWindow.originX;
            var yMargin = bgWindow.originY;
            var wInner = bgWindow.innerW;
            var hInner = bgWindow.innerH;
            if (wInner <= 0 || hInner <= 0)
                return ;

            var cols = Theme.gridColumns;
            var rows = Theme.gridRows;
            var cellW = wInner / cols;
            var cellH = hInner / rows;
            var subDiv = Math.max(1, Theme.microSubdivisions);
            var subW = cellW / subDiv;
            var subH = cellH / subDiv;
            if (Theme.showGridLines) {
                // 1. Micro-grid (faint millimetre drafting lines).
                ctx.save();
                ctx.strokeStyle = Theme.gridLines;
                ctx.globalAlpha = Theme.gridLineOpacity * 0.4;
                ctx.lineWidth = 0.5;
                ctx.beginPath();
                for (var c = 0; c < cols; c++) {
                    for (var sc = 1; sc < subDiv; sc++) {
                        var mx = Math.round(xMargin + (c * cellW) + (sc * subW)) + 0.5;
                        ctx.moveTo(mx, yMargin);
                        ctx.lineTo(mx, yMargin + hInner);
                    }
                }
                for (var r = 0; r < rows; r++) {
                    for (var sr = 1; sr < subDiv; sr++) {
                        var my = Math.round(yMargin + (r * cellH) + (sr * subH)) + 0.5;
                        ctx.moveTo(xMargin, my);
                        ctx.lineTo(xMargin + wInner, my);
                    }
                }
                ctx.stroke();
                ctx.restore();
                // 2. Macro-grid (major coordinate boundaries the drawers snap to).
                ctx.save();
                ctx.strokeStyle = Theme.gridLines;
                ctx.globalAlpha = Theme.gridLineOpacity;
                ctx.lineWidth = 1;
                ctx.beginPath();
                for (var i = 0; i <= cols; i++) {
                    var gx = Math.round(xMargin + (i * cellW)) + 0.5;
                    ctx.moveTo(gx, yMargin);
                    ctx.lineTo(gx, yMargin + hInner);
                }
                for (var j = 0; j <= rows; j++) {
                    var gy = Math.round(yMargin + (j * cellH)) + 0.5;
                    ctx.moveTo(xMargin, gy);
                    ctx.lineTo(xMargin + wInner, gy);
                }
                ctx.stroke();
                ctx.restore();
            }
            // 3. Watermark compass rose (only on the bare drafting canvas).
            if (!Theme.showWorldMap) {
                ctx.save();
                ctx.translate(xMargin + wInner / 2, yMargin + hInner / 2);
                var radius = Math.min(wInner, hInner) * 0.22;
                ctx.strokeStyle = Theme.accentBrass;
                ctx.fillStyle = Theme.accentBrass;
                ctx.globalAlpha = Theme.darkMode ? 0.08 : 0.06;
                ctx.lineWidth = 1.2;
                // Each ring needs its own sub-path, otherwise the arcs are
                // joined by a stray chord across the rose.
                var rings = [radius, radius * 0.85, radius * 0.45];
                for (var ri = 0; ri < rings.length; ri++) {
                    ctx.beginPath();
                    ctx.arc(0, 0, rings[ri], 0, Math.PI * 2);
                    ctx.stroke();
                }
                var points = 8;
                for (var p = 0; p < points; p++) {
                    var isMajor = (p % 2 === 0);
                    var rTip = isMajor ? radius * 0.95 : radius * 0.65;
                    var rBase = radius * 0.2;
                    ctx.save();
                    ctx.rotate(p * Math.PI / 4);
                    ctx.beginPath();
                    ctx.moveTo(0, 0);
                    ctx.lineTo(rBase, 0);
                    ctx.lineTo(0, -rTip);
                    ctx.closePath();
                    ctx.fill();
                    ctx.restore();
                }
                ctx.restore();
            }
            // 4. Vignette around the inner canvas.
            if (Theme.vignetteEnabled) {
                ctx.save();
                var grad = ctx.createRadialGradient(width / 2, height / 2, Math.min(wInner, hInner) * 0.35, width / 2, height / 2, Math.max(width, height) * 0.65);
                grad.addColorStop(0, "transparent");
                grad.addColorStop(1, Theme.darkMode ? "rgba(0, 0, 0, 0.45)" : "rgba(60, 46, 33, 0.15)");
                ctx.fillStyle = grad;
                ctx.fillRect(xMargin, yMargin, wInner, hInner);
                ctx.restore();
            }
        }

        Connections {
            function onGridLinesChanged() {
                chartCanvas.requestPaint();
            }

            function onGridLineOpacityChanged() {
                chartCanvas.requestPaint();
            }

            function onFrameThicknessChanged() {
                chartCanvas.requestPaint();
            }

            function onShowGridLinesChanged() {
                chartCanvas.requestPaint();
            }

            function onGridColumnsChanged() {
                chartCanvas.requestPaint();
            }

            function onGridRowsChanged() {
                chartCanvas.requestPaint();
            }

            function onMicroSubdivisionsChanged() {
                chartCanvas.requestPaint();
            }

            function onAccentBrassChanged() {
                chartCanvas.requestPaint();
            }

            function onDarkModeChanged() {
                chartCanvas.requestPaint();
            }

            function onVignetteEnabledChanged() {
                chartCanvas.requestPaint();
            }

            function onShowWorldMapChanged() {
                chartCanvas.requestPaint();
            }

            target: Theme
        }

    }

    // ================= DESKTOP CLOCK WIDGET =================================
    Item {
        id: bigWidgetContainer

        anchors.centerIn: parent
        width: Math.min(parent.width - 120, 640)
        height: 280
        visible: !Theme.showWorldMap
        z: 3

        // One timer drives both labels instead of two independent ones.
        Timer {
            interval: 1000
            running: bigWidgetContainer.visible
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                var d = new Date();
                bigTimeText.text = Qt.formatDateTime(d, "hh:mm AP");
                bigDateText.text = Qt.formatDateTime(d, "dddd, MMMM d, yyyy").toUpperCase();
            }
        }

        Column {
            anchors.centerIn: parent
            spacing: 6

            Text {
                id: bigTimeText

                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.inkPrimary
                font.family: Theme.fontBlackletter
                font.pixelSize: 64
                opacity: 0.88
            }

            Text {
                id: bigDateText

                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.accentBrass
                font.family: Theme.fontTitle
                font.pixelSize: 18
                font.letterSpacing: 2
                font.bold: true
            }

        }

    }

}
