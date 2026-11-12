import "./map"
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: bgWindow

    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.exclusiveZone: -1
    color: "transparent"
    onWidthChanged: {
        if (width > 0) {
            Theme.screenWidth = width;
        }
    }
    onHeightChanged: {
        if (height > 0) {
            Theme.screenHeight = height;
        }
    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Base paper background when no wallpaper image is selected
    Rectangle {
        anchors.fill: parent
        color: Theme.paperBase
        visible: !Theme.showWorldMap && Theme.wallpaperPath === ""
    }

    // Custom Image Wallpaper Layer (when an image is selected and map is off)
    Image {
        id: customWallpaperImage

        anchors.fill: parent
        source: Theme.wallpaperPath !== "" ? ("file://" + Theme.wallpaperPath) : ""
        fillMode: Image.PreserveAspectCrop
        opacity: Theme.wallpaperOpacity
        visible: !Theme.showWorldMap && Theme.wallpaperPath !== ""
    }

    // Minimal Tiled Paper Texture Layer
    Image {
        id: parchmentTile

        anchors.fill: parent
        source: Theme.texturePath
        fillMode: Image.Tile
        opacity: Theme.darkMode ? 0.25 : 0.3
        visible: !Theme.showWorldMap
    }

    // ================= REALTIME INTERACTIVE WORLD MAP WALLPAPER =================
    Item {
        id: mapWrapper

        visible: Theme.showWorldMap
        clip: true
        z: 1

        anchors {
            fill: parent
            margins: Theme.frameThickness
        }

        WorldMapWallpaper {
            id: worldMap
        }

    }

    // Procedural Grid & Cartographer's Chart Canvas
    Canvas {
        id: chartCanvas

        anchors.fill: parent
        onPaint: {
            var ctx = getContext("2d");
            ctx.clearRect(0, 0, width, height);
            if (!Theme.showGridLines)
                return ;

            var xMargin = Theme.frameThickness;
            var yMargin = Theme.frameThickness;
            var wInner = width - (2 * xMargin);
            var hInner = height - (2 * yMargin);
            var cols = Theme.gridColumns; // 16
            var rows = Theme.gridRows; // 9
            var cellW = wInner / cols;
            var cellH = hInner / rows;
            var subDiv = Theme.microSubdivisions; // 4
            var subW = cellW / subDiv;
            var subH = cellH / subDiv;
            // 1. Draw Micro-grid lines (faint millimeter drafting lines)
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
            // 2. Draw Macro-grid lines (major coordinate boundaries)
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
            // 3. Draw Watermark Compass Rose in the center (only when not in world map mode)
            if (!Theme.showWorldMap) {
                ctx.save();
                var centerX = width / 2;
                var centerY = height / 2;
                var radius = Math.min(wInner, hInner) * 0.22;
                ctx.translate(centerX, centerY);
                ctx.strokeStyle = Theme.accentBrass;
                ctx.fillStyle = Theme.accentBrass;
                ctx.globalAlpha = Theme.darkMode ? 0.08 : 0.06;
                ctx.lineWidth = 1.2;
                ctx.beginPath();
                ctx.arc(0, 0, radius, 0, Math.PI * 2);
                ctx.arc(0, 0, radius * 0.85, 0, Math.PI * 2);
                ctx.arc(0, 0, radius * 0.45, 0, Math.PI * 2);
                ctx.stroke();
                var points = 8;
                for (var p = 0; p < points; p++) {
                    var angle = (p * Math.PI / 4);
                    var isMajor = (p % 2 === 0);
                    var rTip = isMajor ? radius * 0.95 : radius * 0.65;
                    var rBase = radius * 0.2;
                    ctx.save();
                    ctx.rotate(angle);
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
            // 4. Subtle Vignette Border around inner canvas
            ctx.save();
            var grad = ctx.createRadialGradient(width / 2, height / 2, Math.min(wInner, hInner) * 0.35, width / 2, height / 2, Math.max(width, height) * 0.65);
            grad.addColorStop(0, "transparent");
            grad.addColorStop(1, Theme.darkMode ? "rgba(0, 0, 0, 0.45)" : "rgba(60, 46, 33, 0.15)");
            ctx.fillStyle = grad;
            ctx.fillRect(xMargin, yMargin, wInner, hInner);
            ctx.restore();
        }

        Connections {
            function onPaperBaseChanged() {
                chartCanvas.requestPaint();
            }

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

            function onCellWidthChanged() {
                chartCanvas.requestPaint();
            }

            function onCellHeightChanged() {
                chartCanvas.requestPaint();
            }

            function onWallpaperPathChanged() {
                chartCanvas.requestPaint();
            }

            function onShowWorldMapChanged() {
                chartCanvas.requestPaint();
            }

            target: Theme
        }

    }

    // ================= BIG CARTOGRAPHIC DESKTOP WIDGET =================
    Item {
        id: bigWidgetContainer

        anchors.centerIn: parent
        width: Math.min(parent.width - 120, 640)
        height: 280
        visible: !Theme.showWorldMap

        Column {
            anchors.centerIn: parent
            spacing: 6

            // Big Clock in UnifrakturMaguntia (Blackletter)
            Text {
                id: bigTimeText

                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.inkPrimary
                font.family: Theme.fontBlackletter
                font.pixelSize: 64
                opacity: 0.88

                Timer {
                    interval: 1000
                    running: bigWidgetContainer.visible
                    repeat: true
                    triggeredOnStart: true
                    onTriggered: {
                        var d = new Date();
                        bigTimeText.text = Qt.formatDateTime(d, "hh:mm AP");
                    }
                }

            }

            // Date in Cinzel (Classical Roman Serif)
            Text {
                id: bigDateText

                anchors.horizontalCenter: parent.horizontalCenter
                color: Theme.accentBrass
                font.family: Theme.fontTitle
                font.pixelSize: 18
                font.letterSpacing: 2
                font.bold: true

                Timer {
                    interval: 1000
                    running: bigWidgetContainer.visible
                    repeat: true
                    triggeredOnStart: true
                    onTriggered: {
                        var d = new Date();
                        bigDateText.text = Qt.formatDateTime(d, "dddd, MMMM d, yyyy").toUpperCase();
                    }
                }

            }

        }

    }

}
