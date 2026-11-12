import ".."
import "../assets/maps/MapData.js" as MapData
import "../assets/maps/VectorMapData.js" as VData
import QtQuick
import QtQuick.Layouts

Item {
    // Vertical pan in base units
    // 381.97186 (True Miller R)
    // =========================================================================
    // 5. NATIVE SCREEN RESOLUTION VECTOR CANVAS (Infinite DPI at ANY Zoom)
    // =========================================================================

    id: mapRoot

    // =========================================================================
    // 1. PURE VECTOR CARTOGRAPHY ENGINE & TRUE CONFORMAL PROJECTION MATH
    // =========================================================================
    property real zoom: 1
    // Sensible desktop zoom: 1.0 to 3.5
    property real panOffsetX: 0
    // Horizontal pan in base units
    property real panOffsetY: 0
    property bool showTerminator: true // Solar Day / Night Terminator
    property bool showGraticule: true // UTC Meridians & Parallels
    property bool showLabels: true // Country & Ocean Typography
    // Base coordinate dimensions (True 1:1 conformal scale at equator)
    readonly property real baseW: VData.mapWidth
    // 2400.0
    readonly property real baseH: VData.mapHeight
    // 1300.0
    readonly property real midX: VData.midX
    // 1200.0
    readonly property real midY: VData.midY
    // 650.0
    readonly property real scaleX: VData.scaleX
    // 6.6666667
    readonly property real scaleY: VData.scaleY
    // Fit scale to match the 16:9 inner drafting viewport exactly without stretch
    readonly property real fitScale: Math.max(width / baseW, height / baseH)
    readonly property real totalScale: fitScale * zoom
    // =========================================================================
    // 3. ASTRONOMICAL SOLAR CALCULATOR (Realtime NOAA Declination)
    // =========================================================================
    property real solarDeclination: 0
    property real subsolarLon: 0
    property real solarElevationAtCursor: 0
    // =========================================================================
    // 4. SPATIAL COUNTRY HIT-TEST & HOVER TELEMETRY (Zero Emoji in metrics)
    // =========================================================================
    property var countriesMeta: ({
    })
    property var hitGrid: null
    property int gridW: 720
    property int gridH: 360
    property bool dataLoaded: false
    property bool cursorInside: true
    property real cursorLat: 0
    property real cursorLon: 0
    property var hoveredCountry: null
    property string localTimeStr: "--:--:--"
    property string localTzStr: "UTC"
    property string dayNightStatus: "Daytime"
    property real lastHoverX: -1
    property real lastHoverY: -1

    function proj(lon, lat) {
        var x = (lon + 180) * scaleX;
        var latClamped = Math.max(-82, Math.min(82, lat));
        var latRad = latClamped * Math.PI / 180;
        var millerY = 1.25 * Math.log(Math.tan(Math.PI / 4 + 0.4 * latRad));
        var y = midY - scaleY * millerY;
        return {
            "x": x,
            "y": y
        };
    }

    function invProj(bx, by) {
        var lon = (bx / scaleX) - 180;
        lon = ((lon + 180) % 360 + 360) % 360 - 180;
        var millerY = (midY - by) / scaleY;
        var latRad = 2.5 * (Math.atan(Math.exp(0.8 * millerY)) - Math.PI / 4);
        var lat = latRad * 180 / Math.PI;
        lat = Math.max(-82, Math.min(82, lat));
        return {
            "lon": lon,
            "lat": lat
        };
    }

    function screenToBase(sx, sy) {
        var camBx = midX + panOffsetX;
        var camBy = midY + panOffsetY;
        var bx = camBx + (sx - width / 2) / totalScale;
        var by = camBy + (sy - height / 2) / totalScale;
        var bxWrapped = ((bx % baseW) + baseW) % baseW;
        return {
            "bx": bxWrapped,
            "by": by,
            "rawBx": bx
        };
    }

    function baseToScreen(bx, by) {
        var camBx = midX + panOffsetX;
        var camBy = midY + panOffsetY;
        var sx = (width / 2) + (bx - camBx) * totalScale;
        var sy = (height / 2) + (by - camBy) * totalScale;
        return {
            "x": sx,
            "y": sy
        };
    }

    function screenToLonLat(sx, sy) {
        var b = screenToBase(sx, sy);
        return invProj(b.bx, b.by);
    }

    function lonLatToScreen(lon, lat) {
        var p = proj(lon, lat);
        return baseToScreen(p.x, p.y);
    }

    // =========================================================================
    // 2. SMOOTH PAN & CURSOR-PINNED ZOOM MECHANICS
    // =========================================================================
    function panBy(dx, dy) {
        var bdx = dx / totalScale;
        var bdy = dy / totalScale;
        var newPanX = panOffsetX - bdx;
        while (newPanX > baseW / 2)newPanX -= baseW
        while (newPanX < -baseW / 2)newPanX += baseW
        var maxPanY = baseH * 0.35;
        panOffsetX = newPanX;
        panOffsetY = Math.max(-maxPanY, Math.min(maxPanY, panOffsetY - bdy));
    }

    function zoomAt(mx, my, delta) {
        var oldZoom = zoom;
        var newZoom = Math.max(1, Math.min(3.5, oldZoom + delta));
        if (Math.abs(newZoom - oldZoom) < 0.001)
            return ;

        var bBefore = screenToBase(mx, my);
        var newTotalScale = fitScale * newZoom;
        var camBx = bBefore.rawBx - (mx - width / 2) / newTotalScale;
        var camBy = bBefore.by - (my - height / 2) / newTotalScale;
        var newPanX = camBx - midX;
        while (newPanX > baseW / 2)newPanX -= baseW
        while (newPanX < -baseW / 2)newPanX += baseW
        var maxPanY = baseH * 0.35;
        panOffsetX = newPanX;
        panOffsetY = Math.max(-maxPanY, Math.min(maxPanY, camBy - midY));
        zoom = newZoom;
    }

    function resetView() {
        zoomAnim.stop();
        panXAnim.stop();
        panYAnim.stop();
        zoomAnim.to = 1;
        panXAnim.to = 0;
        panYAnim.to = 0;
        zoomAnim.start();
        panXAnim.start();
        panYAnim.start();
    }

    function updateSolarPosition() {
        var now = new Date();
        var start = new Date(now.getFullYear(), 0, 0);
        var diff = now - start;
        var oneDay = 1000 * 60 * 60 * 24;
        var dayOfYear = Math.floor(diff / oneDay);
        var utcHours = now.getUTCHours() + now.getUTCMinutes() / 60 + now.getUTCSeconds() / 3600;
        var gamma = 2 * Math.PI / 365 * (dayOfYear - 1 + (utcHours - 12) / 24);
        var delta = 0.006918 - 0.399912 * Math.cos(gamma) + 0.070257 * Math.sin(gamma) - 0.006758 * Math.cos(2 * gamma) + 0.000907 * Math.sin(2 * gamma);
        solarDeclination = delta;
        var eot = 229.18 * (7.5e-05 + 0.001868 * Math.cos(gamma) - 0.032077 * Math.sin(gamma) - 0.014615 * Math.cos(2 * gamma) - 0.040849 * Math.sin(2 * gamma));
        var eotDeg = eot / 4;
        var subLon = (12 - utcHours) * 15 - eotDeg;
        while (subLon > 180)subLon -= 360
        while (subLon < -180)subLon += 360
        subsolarLon = subLon;
    }

    function handleHover(mx, my) {
        cursorInside = true;
        var dDist = Math.abs(mx - lastHoverX) + Math.abs(my - lastHoverY);
        if (dDist < 3 && hoveredCountry !== null)
            return ;

        lastHoverX = mx;
        lastHoverY = my;
        var coord = screenToLonLat(mx, my);
        cursorLat = coord.lat;
        cursorLon = coord.lon;
        // Solar Elevation at Cursor
        var latRad = coord.lat * Math.PI / 180;
        var delta = solarDeclination;
        var dlonRad = (coord.lon - subsolarLon) * Math.PI / 180;
        var sinAlpha = Math.sin(latRad) * Math.sin(delta) + Math.cos(latRad) * Math.cos(delta) * Math.cos(dlonRad);
        var elevDeg = Math.asin(Math.max(-1, Math.min(1, sinAlpha))) * 180 / Math.PI;
        solarElevationAtCursor = elevDeg;
        // Clean status strings without emojis
        if (elevDeg > 6)
            dayNightStatus = "Daytime (Sun +" + Math.round(elevDeg) + "°)";
        else if (elevDeg > 0)
            dayNightStatus = "Golden Dawn (+" + Math.round(elevDeg) + "°)";
        else if (elevDeg > -6)
            dayNightStatus = "Civil Twilight (" + Math.round(elevDeg) + "°)";
        else
            dayNightStatus = "Nighttime (Sun " + Math.round(elevDeg) + "°)";
        // Country Hit-test
        var country = null;
        if (dataLoaded && hitGrid) {
            var gx = Math.floor((coord.lon + 180) * (gridW / 360)) % gridW;
            if (gx < 0)
                gx += gridW;

            var gy = Math.floor((90 - coord.lat) * (gridH / 180));
            gy = Math.max(0, Math.min(gridH - 1, gy));
            var cid = hitGrid[gy * gridW + gx];
            if (cid > 0 && countriesMeta[cid.toString()])
                country = countriesMeta[cid.toString()];

        }
        hoveredCountry = country;
        // Local Time in Hovered Region
        var tzOff = (country && country.tz !== undefined) ? country.tz : Math.round(coord.lon / 15);
        var nowUtc = Date.now();
        var localMs = nowUtc + (tzOff * 3600 * 1000);
        var d = new Date(localMs);
        var hUtc = d.getUTCHours();
        var mUtc = d.getUTCMinutes();
        var sUtc = d.getUTCSeconds();
        var ampm = hUtc >= 12 ? "PM" : "AM";
        var h12 = hUtc % 12;
        if (h12 === 0)
            h12 = 12;

        var pad = function pad(n) {
            return (n < 10 ? "0" : "") + n;
        };
        localTimeStr = pad(h12) + ":" + pad(mUtc) + ":" + pad(sUtc) + " " + ampm;
        localTzStr = "UTC" + (tzOff >= 0 ? "+" : "") + tzOff;
    }

    function requestMapPaint() {
        if (typeof mapCanvas !== "undefined" && mapCanvas)
            mapCanvas.requestPaint();

    }

    function requestHudPaint() {
        if (typeof hudCanvas !== "undefined" && hudCanvas)
            hudCanvas.requestPaint();

    }

    anchors.fill: parent
    clip: true
    onZoomChanged: {
        requestMapPaint();
        requestHudPaint();
    }
    onPanOffsetXChanged: {
        requestMapPaint();
    }
    onPanOffsetYChanged: {
        requestMapPaint();
    }
    onWidthChanged: {
        requestMapPaint();
        requestHudPaint();
    }
    onHeightChanged: {
        requestMapPaint();
        requestHudPaint();
    }
    onShowLabelsChanged: requestMapPaint()
    onShowTerminatorChanged: requestMapPaint()
    onShowGraticuleChanged: requestMapPaint()
    Component.onCompleted: {
        updateSolarPosition();
        countriesMeta = MapData.countriesMeta;
        gridW = MapData.gridW;
        gridH = MapData.gridH;
        var rle = MapData.rleGrid;
        var total = gridW * gridH;
        var grid = new Int32Array(total);
        var ptr = 0;
        for (var i = 0; i < rle.length; i += 2) {
            var count = rle[i];
            var val = rle[i + 1];
            for (var c = 0; c < count; c++) {
                grid[ptr++] = val;
            }
        }
        hitGrid = grid;
        dataLoaded = true;
    }

    NumberAnimation {
        id: zoomAnim

        target: mapRoot
        property: "zoom"
        duration: 320
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: panXAnim

        target: mapRoot
        property: "panOffsetX"
        duration: 320
        easing.type: Easing.OutCubic
    }

    NumberAnimation {
        id: panYAnim

        target: mapRoot
        property: "panOffsetY"
        duration: 320
        easing.type: Easing.OutCubic
    }

    Connections {
        function onDarkModeChanged() {
            requestMapPaint();
            requestHudPaint();
        }

        function onPaperBaseChanged() {
            requestMapPaint();
        }

        function onPaperSecondaryChanged() {
            requestMapPaint();
        }

        function onAccentBrassChanged() {
            requestMapPaint();
            requestHudPaint();
        }

        function onInkPrimaryChanged() {
            requestMapPaint();
            requestHudPaint();
        }

        function onInkSecondaryChanged() {
            requestMapPaint();
            requestHudPaint();
        }

        function onFrameBorderChanged() {
            requestMapPaint();
            requestHudPaint();
        }

        function onGridLinesChanged() {
            requestMapPaint();
            requestHudPaint();
        }

        function onAccentAlertChanged() {
            requestMapPaint();
        }

        target: Theme
    }

    Timer {
        id: solarTimer

        interval: 30000
        running: mapRoot.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            updateSolarPosition();
            requestMapPaint();
        }
    }

    Timer {
        interval: 1000
        running: mapRoot.visible && mapRoot.cursorInside
        repeat: true
        onTriggered: {
            if (!mapRoot.cursorInside)
                return ;

            var tzOff = (mapRoot.hoveredCountry && mapRoot.hoveredCountry.tz !== undefined) ? mapRoot.hoveredCountry.tz : Math.round(mapRoot.cursorLon / 15);
            var nowUtc = Date.now();
            var localMs = nowUtc + (tzOff * 3600 * 1000);
            var d = new Date(localMs);
            var hUtc = d.getUTCHours();
            var mUtc = d.getUTCMinutes();
            var sUtc = d.getUTCSeconds();
            var ampm = hUtc >= 12 ? "PM" : "AM";
            var h12 = hUtc % 12;
            if (h12 === 0)
                h12 = 12;

            var pad = function pad(n) {
                return (n < 10 ? "0" : "") + n;
            };
            mapRoot.localTimeStr = pad(h12) + ":" + pad(mUtc) + ":" + pad(sUtc) + " " + ampm;
        }
    }

    // =========================================================================
    // 5. NATIVE HIGH-PERFORMANCE VECTOR ENGINE & ZERO-LAG GPU PIPELINE
    // =========================================================================
    Item {
        id: mapViewport

        readonly property real canvasMargin: 120

        anchors.fill: parent
        clip: true

        Item {
            id: canvasContainer

            x: -mapViewport.canvasMargin
            y: -mapViewport.canvasMargin
            width: mapViewport.width + mapViewport.canvasMargin * 2
            height: mapViewport.height + mapViewport.canvasMargin * 2

            // Layer 1: Consolidated Single-Pass Vector & Cartographic Scene Graph Canvas
            Canvas {
                id: mapCanvas

                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    var w = width;
                    var h = height;
                    if (w <= 0 || h <= 0)
                        return ;

                    // Palette Theme Mapping strictly derived from active Theme
                    var colOcean = Theme.paperBase;
                    var colLand = Theme.paperSecondary;
                    var colBorder = Theme.frameBorder;
                    var colCoast = Theme.accentBrass;
                    var colPrime = Theme.accentAlert;
                    var colGrid = Theme.gridLines;
                    var colTextMajor = Theme.inkPrimary;
                    var colTextMinor = Theme.inkSecondary;
                    // 1. Ocean base fill
                    ctx.fillStyle = colOcean;
                    ctx.fillRect(0, 0, w, h);
                    var s = mapRoot.totalScale;
                    var camBx = mapRoot.midX + mapRoot.panOffsetX;
                    var camBy = mapRoot.midY + mapRoot.panOffsetY;
                    // 2. Nautical Diagonal Ocean & Sea Hatching ///////
                    // Elegant positive-slope engraved hatching (bottom-left to top-right)
                    // Beautifully visible in dark mode, masked cleanly on landmasses!
                    ctx.save();
                    ctx.strokeStyle = Theme.darkMode ? "rgba(229, 169, 60, 0.38)" : "rgba(74, 59, 50, 0.22)";
                    ctx.lineWidth = 0.85;
                    var hatchSpacing = 14;
                    var hatchNetOff = (((-(camBx + camBy) * s) % hatchSpacing) + hatchSpacing) % hatchSpacing;
                    ctx.beginPath();
                    for (var d = -h - hatchSpacing; d < w + h + hatchSpacing; d += hatchSpacing) {
                        var startX = d + hatchNetOff;
                        ctx.moveTo(startX, h);
                        ctx.lineTo(startX + h, 0);
                    }
                    ctx.stroke();
                    ctx.restore();
                    // 3. Fast Viewport Bounding Box & Active World Copies Culling (120 FPS Optimization)
                    var minVisBaseX = camBx - (w / 2) / s;
                    var maxVisBaseX = camBx + (w / 2) / s;
                    var minVisBaseY = camBy - (h / 2) / s;
                    var maxVisBaseY = camBy + (h / 2) / s;
                    var activeCopies = [];
                    for (var wc = -1; wc <= 1; wc++) {
                        var copyOffset = wc * mapRoot.baseW;
                        if (copyOffset + mapRoot.baseW >= minVisBaseX - 50 && copyOffset <= maxVisBaseX + 50)
                            activeCopies.push(copyOffset);

                    }
                    if (activeCopies.length === 0)
                        activeCopies = [0];

                    // 4. Draw Meridians & Parallels (Graticule)
                    if (mapRoot.showGraticule) {
                        // Meridians
                        ctx.save();
                        for (var aw = 0; aw < activeCopies.length; aw++) {
                            var merOff = activeCopies[aw];
                            for (var m = 0; m < VData.meridians.length; m++) {
                                var mer = VData.meridians[m];
                                var merSx = (w / 2) + (mer.x + merOff - camBx) * s;
                                if (merSx < -30 || merSx > w + 30)
                                    continue;

                                ctx.beginPath();
                                ctx.moveTo(merSx, 0);
                                ctx.lineTo(merSx, h);
                                if (mer.isPrime) {
                                    ctx.strokeStyle = colPrime;
                                    ctx.globalAlpha = 0.9;
                                    ctx.lineWidth = 0.8;
                                    ctx.stroke();
                                } else if (mer.isMajor) {
                                    ctx.strokeStyle = colGrid;
                                    ctx.globalAlpha = 0.22;
                                    ctx.lineWidth = 0.5;
                                    ctx.stroke();
                                } else {
                                    ctx.strokeStyle = colGrid;
                                    ctx.globalAlpha = 0.1;
                                    ctx.lineWidth = 0.4;
                                    ctx.stroke();
                                }
                                // UTC Badges
                                if (Math.abs(mer.tz) <= 12) {
                                    ctx.save();
                                    ctx.fillStyle = colLand;
                                    ctx.strokeStyle = mer.isPrime ? colPrime : colBorder;
                                    ctx.lineWidth = 0.6;
                                    ctx.fillRect(merSx - 11, 8, 22, 14);
                                    ctx.strokeRect(merSx - 11, 8, 22, 14);
                                    ctx.fillRect(merSx - 11, h - 22, 22, 14);
                                    ctx.strokeRect(merSx - 11, h - 22, 22, 14);
                                    ctx.fillStyle = mer.isPrime ? colPrime : colTextMajor;
                                    ctx.font = "bold 8px monospace";
                                    ctx.textAlign = "center";
                                    ctx.textBaseline = "middle";
                                    ctx.fillText(mer.label, merSx, 15);
                                    ctx.fillText(mer.label, merSx, h - 15);
                                    ctx.restore();
                                }
                            }
                        }
                        ctx.restore();
                        // Parallels
                        ctx.save();
                        for (var p = 0; p < VData.parallels.length; p++) {
                            var par = VData.parallels[p];
                            var parSy = (h / 2) + (par.y - camBy) * s;
                            if (parSy < -20 || parSy > h + 20)
                                continue;

                            ctx.beginPath();
                            ctx.moveTo(0, parSy);
                            ctx.lineTo(w, parSy);
                            if (par.lat === 0) {
                                ctx.strokeStyle = colCoast;
                                ctx.globalAlpha = 0.8;
                                ctx.lineWidth = 0.8;
                            } else if (par.isMajor) {
                                ctx.strokeStyle = colGrid;
                                ctx.globalAlpha = 0.18;
                                ctx.lineWidth = 0.5;
                            } else {
                                ctx.strokeStyle = colGrid;
                                ctx.globalAlpha = 0.08;
                                ctx.lineWidth = 0.4;
                            }
                            ctx.stroke();
                            if (par.label && par.isMajor) {
                                ctx.fillStyle = (par.lat === 0) ? colCoast : colTextMinor;
                                ctx.font = "8px " + Theme.fontTitle;
                                ctx.textAlign = "left";
                                ctx.textBaseline = "bottom";
                                ctx.fillText(par.label, 20, parSy - 3);
                            }
                        }
                        ctx.restore();
                    }
                    // 5. Draw Sovereign Country Landmass Polygons & Razor-Sharp Borders
                    // Solid opaque fill cleanly masks out ocean hatching under all land!
                    ctx.save();
                    ctx.fillStyle = colLand;
                    ctx.strokeStyle = colBorder;
                    ctx.globalAlpha = 1;
                    ctx.lineWidth = 0.5;
                    for (var rw = 0; rw < activeCopies.length; rw++) {
                        var ringOff = activeCopies[rw];
                        ctx.beginPath();
                        var anyRingInView = false;
                        for (var r = 0; r < VData.rings.length; r++) {
                            var bbox = VData.ringBboxes[r];
                            if (bbox && (bbox[2] + ringOff < minVisBaseX || bbox[0] + ringOff > maxVisBaseX || bbox[3] < minVisBaseY || bbox[1] > maxVisBaseY))
                                continue;

                            var ring = VData.rings[r];
                            var startSx = (w / 2) + (ring[0] + ringOff - camBx) * s;
                            var startSy = (h / 2) + (ring[1] - camBy) * s;
                            ctx.moveTo(startSx, startSy);
                            for (var j = 2; j < ring.length; j += 2) {
                                var ptSx = (w / 2) + (ring[j] + ringOff - camBx) * s;
                                var ptSy = (h / 2) + (ring[j + 1] - camBy) * s;
                                ctx.lineTo(ptSx, ptSy);
                            }
                            ctx.closePath();
                            anyRingInView = true;
                        }
                        if (anyRingInView) {
                            ctx.fill();
                            ctx.stroke();
                            // Delicate Coastline Stroke
                            ctx.save();
                            ctx.strokeStyle = colCoast;
                            ctx.globalAlpha = 0.7;
                            ctx.lineWidth = 0.7;
                            ctx.stroke();
                            ctx.restore();
                        }
                    }
                    ctx.restore();
                    // 6. Astronomical Real-time Day / Night Solar Terminator Shadow
                    if (mapRoot.showTerminator) {
                        var delta = mapRoot.solarDeclination;
                        var subLon = mapRoot.subsolarLon;
                        var tanDelta = Math.tan(delta);
                        if (Math.abs(tanDelta) < 0.0001)
                            tanDelta = 0.0001;

                        var step = 16;
                        var curve = [];
                        for (var curX = 0; curX <= w; curX += step) {
                            var bxVal = camBx + (curX - w / 2) / s;
                            var coordVal = mapRoot.invProj(bxVal, mapRoot.midY);
                            var dlonRadVal = (coordVal.lon - subLon) * Math.PI / 180;
                            var tanLatVal = -Math.cos(dlonRadVal) / tanDelta;
                            var latRadVal = Math.atan(tanLatVal);
                            var latDegVal = latRadVal * 180 / Math.PI;
                            var pProj = mapRoot.proj(coordVal.lon, latDegVal);
                            var pSy = (h / 2) + (pProj.y - camBy) * s;
                            curve.push({
                                "x": curX,
                                "y": pSy
                            });
                        }
                        if (curve.length > 0) {
                            ctx.save();
                            ctx.beginPath();
                            if (delta < 0) {
                                ctx.moveTo(0, -100);
                                for (var ci = 0; ci < curve.length; ci++) {
                                    ctx.lineTo(curve[ci].x, curve[ci].y);
                                }
                                ctx.lineTo(w, -100);
                                ctx.closePath();
                            } else {
                                ctx.moveTo(0, h + 100);
                                for (var cj = 0; cj < curve.length; cj++) {
                                    ctx.lineTo(curve[cj].x, curve[cj].y);
                                }
                                ctx.lineTo(w, h + 100);
                                ctx.closePath();
                            }
                            ctx.fillStyle = Theme.darkMode ? "rgba(6, 10, 18, 0.58)" : "rgba(35, 25, 18, 0.38)";
                            ctx.fill();
                            // Refined Golden Twilight Dawn / Dusk Glow Line (Thin 1.2px)
                            ctx.beginPath();
                            for (var ck = 0; ck < curve.length; ck++) {
                                if (ck === 0)
                                    ctx.moveTo(curve[ck].x, curve[ck].y);
                                else
                                    ctx.lineTo(curve[ck].x, curve[ck].y);
                            }
                            ctx.strokeStyle = Theme.darkMode ? "rgba(235, 150, 50, 0.85)" : "rgba(180, 100, 30, 0.75)";
                            ctx.lineWidth = 1.2;
                            ctx.stroke();
                            // Soft secondary golden dawn aura (Refined 3.5px)
                            ctx.strokeStyle = Theme.darkMode ? "rgba(255, 195, 80, 0.25)" : "rgba(215, 135, 45, 0.20)";
                            ctx.lineWidth = 3.5;
                            ctx.stroke();
                            ctx.restore();
                        }
                    }
                    // 7. Razor-Sharp Vector Typography (Rendered on top of night shadow!)
                    if (mapRoot.showLabels) {
                        // Ocean Typography
                        ctx.save();
                        for (var ow = 0; ow < activeCopies.length; ow++) {
                            var ocOff = activeCopies[ow];
                            for (var o = 0; o < VData.oceanLabels.length; o++) {
                                var oc = VData.oceanLabels[o];
                                if (mapRoot.zoom < oc.minZoom)
                                    continue;

                                var ocSx = (w / 2) + (oc.x + ocOff - camBx) * s;
                                var ocSy = (h / 2) + (oc.y - camBy) * s;
                                if (ocSx < -150 || ocSx > w + 150 || ocSy < -30 || ocSy > h + 30)
                                    continue;

                                ctx.fillStyle = colTextMinor;
                                ctx.globalAlpha = 0.5;
                                ctx.font = "italic " + Math.max(8, Math.round(oc.size * Math.min(1.4, s))) + "px " + Theme.fontTitle;
                                ctx.textAlign = "center";
                                ctx.textBaseline = "middle";
                                ctx.fillText(oc.name, ocSx, ocSy);
                            }
                        }
                        ctx.restore();
                        // Sovereign Country Typography with Multi-Tier Semantic Zoom (Zero Duplicates!)
                        ctx.save();
                        for (var lw = 0; lw < activeCopies.length; lw++) {
                            var lblOff = activeCopies[lw];
                            for (var l = 0; l < VData.countryLabels.length; l++) {
                                var cl = VData.countryLabels[l];
                                if (mapRoot.zoom < cl.minZoom - 0.05)
                                    continue;

                                var clSx = (w / 2) + (cl.x + lblOff - camBx) * s;
                                var clSy = (h / 2) + (cl.y - camBy) * s;
                                if (clSx < -80 || clSx > w + 80 || clSy < -30 || clSy > h + 30)
                                    continue;

                                var fontSize = Math.max(7, Math.round(cl.size * Math.min(1.3, s)));
                                ctx.fillStyle = colTextMajor;
                                ctx.font = "bold " + fontSize + "px " + Theme.fontTitle;
                                ctx.textAlign = "center";
                                ctx.textBaseline = "middle";
                                ctx.fillText(cl.name, clSx, clSy);
                            }
                        }
                        ctx.restore();
                    }
                }
            }

            // GPU Hardware Transform (120 FPS Buttery-Smooth Zero-CPU Movement)
            transform: Translate {
                x: mapMouseArea.dragDeltaX
                y: mapMouseArea.dragDeltaY
            }

        }

        // Layer 2: Fixed Cartographic HUD Canvas (Scale Bar & Compass Rose)
        // Stays permanently pinned to screen corners during panning!
        Canvas {
            id: hudCanvas

            anchors.fill: parent
            z: 6
            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);
                var w = width;
                var h = height;
                if (w <= 0 || h <= 0)
                    return ;

                var colBorder = Theme.frameBorder;
                var colCoast = Theme.accentBrass;
                var colGrid = Theme.gridLines;
                var colTextMinor = Theme.inkSecondary;
                var s = mapRoot.totalScale;
                // 1. Scale Bar (Bottom-Left)
                ctx.save();
                var legX = 50;
                var legY = h - 65;
                ctx.fillStyle = colTextMinor;
                ctx.font = "bold 9px " + Theme.fontTitle;
                ctx.textAlign = "left";
                ctx.fillText("SCALE 1:85,000,000 AT 0°", legX, legY);
                ctx.font = "8px " + Theme.fontTitle;
                ctx.fillText("MILLER CYLINDRICAL PROJECTION • TRUE UTC MERIDIAN GRID", legX, legY + 12);
                var scaleBarPx = Math.round(160 * Math.min(1.5, s));
                ctx.beginPath();
                ctx.moveTo(legX, legY + 22);
                ctx.lineTo(legX + scaleBarPx, legY + 22);
                ctx.moveTo(legX, legY + 18);
                ctx.lineTo(legX + scaleBarPx, legY + 26);
                ctx.moveTo(legX + scaleBarPx / 2, legY + 19);
                ctx.lineTo(legX + scaleBarPx / 2, legY + 25);
                ctx.moveTo(legX + scaleBarPx, legY + 18);
                ctx.lineTo(legX + scaleBarPx, legY + 26);
                ctx.strokeStyle = colCoast;
                ctx.lineWidth = 1;
                ctx.stroke();
                ctx.font = "8px monospace";
                ctx.fillText("0", legX, legY + 34);
                ctx.textAlign = "center";
                ctx.fillText("1000 km", legX + scaleBarPx / 2, legY + 34);
                ctx.textAlign = "right";
                ctx.fillText("2000 km", legX + scaleBarPx, legY + 34);
                ctx.restore();
                // 2. Compass Rose Watermark (Bottom-Right)
                ctx.save();
                var crX = w - 100;
                var crY = h - 80;
                ctx.translate(crX, crY);
                ctx.beginPath();
                ctx.arc(0, 0, 24, 0, Math.PI * 2);
                ctx.strokeStyle = colGrid;
                ctx.globalAlpha = 0.25;
                ctx.lineWidth = 0.8;
                ctx.stroke();
                var starPts = [[0, -26, 3, -5, 0, 0, colCoast], [0, -26, -3, -5, 0, 0, colBorder], [0, 26, -3, 5, 0, 0, colCoast], [0, 26, 3, 5, 0, 0, colBorder], [26, 0, 5, 3, 0, 0, colCoast], [26, 0, 5, -3, 0, 0, colBorder], [-26, 0, -5, -3, 0, 0, colCoast], [-26, 0, -5, 3, 0, 0, colBorder]];
                for (var si = 0; si < starPts.length; si++) {
                    var sp = starPts[si];
                    ctx.beginPath();
                    ctx.moveTo(sp[0], sp[1]);
                    ctx.lineTo(sp[2], sp[3]);
                    ctx.lineTo(sp[4], sp[5]);
                    ctx.closePath();
                    ctx.fillStyle = sp[6];
                    ctx.fill();
                }
                ctx.fillStyle = colCoast;
                ctx.font = "bold 9px " + Theme.fontTitle;
                ctx.textAlign = "center";
                ctx.textBaseline = "bottom";
                ctx.fillText("N", 0, -28);
                ctx.restore();
            }
        }

    }

    // =========================================================================
    // 6. PRECISION NAUTICAL CROSSHAIR RETICLE (From User Reference Image)
    // =========================================================================
    Item {
        id: crosshairReticle

        width: 48
        height: 48
        x: (mapMouseArea.mouseX > 0 ? mapMouseArea.mouseX : mapRoot.width / 2) - width / 2
        y: (mapMouseArea.mouseY > 0 ? mapMouseArea.mouseY : mapRoot.height / 2) - height / 2
        visible: mapRoot.cursorInside && !mapMouseArea.isDragging
        z: 9

        // 1. Center dot
        Rectangle {
            anchors.centerIn: parent
            width: 3
            height: 3
            radius: 1.5
            color: Theme.accentBrass
        }

        // 2. Small inner target circle (radius 5px, diameter 10px)
        Rectangle {
            anchors.centerIn: parent
            width: 10
            height: 10
            radius: 5
            color: "transparent"
            border.color: Theme.accentBrass
            border.width: 1
        }

        // 3. Concentric double ring (radius 11px & 13px)
        Rectangle {
            anchors.centerIn: parent
            width: 22
            height: 22
            radius: 11
            color: "transparent"
            border.color: Theme.accentBrass
            border.width: 1
        }

        Rectangle {
            anchors.centerIn: parent
            width: 26
            height: 26
            radius: 13
            color: "transparent"
            border.color: Theme.accentBrass
            border.width: 1
        }

        // 4. Outer main ring (radius 20px, subtle drafting line)
        Rectangle {
            anchors.centerIn: parent
            width: 40
            height: 40
            radius: 20
            color: "transparent"
            border.color: Theme.accentBrass
            border.width: 1
            opacity: 0.65
        }

        // 5. Crosshair Axes (from inner circle r=5 to outer circle r=20)
        // Left
        Rectangle {
            x: 4
            y: 23.5
            width: 15
            height: 1
            color: Theme.accentBrass
        }

        // Right
        Rectangle {
            x: 29
            y: 23.5
            width: 15
            height: 1
            color: Theme.accentBrass
        }

        // Top
        Rectangle {
            x: 23.5
            y: 4
            width: 1
            height: 15
            color: Theme.accentBrass
        }

        // Bottom
        Rectangle {
            x: 23.5
            y: 29
            width: 1
            height: 15
            color: Theme.accentBrass
        }

        // 6. Cardinal Axis Outer Ticks (from r=21 to r=24)
        // Left tick
        Rectangle {
            x: 0
            y: 23.5
            width: 3
            height: 1
            color: Theme.accentBrass
        }

        // Right tick
        Rectangle {
            x: 45
            y: 23.5
            width: 3
            height: 1
            color: Theme.accentBrass
        }

        // Top tick
        Rectangle {
            x: 23.5
            y: 0
            width: 1
            height: 3
            color: Theme.accentBrass
        }

        // Bottom tick
        Rectangle {
            x: 23.5
            y: 45
            width: 1
            height: 3
            color: Theme.accentBrass
        }

    }

    // =========================================================================
    // 7. INTERACTIVE MOUSE CONTROLLER (Pan, Zoom, Hover with Blank Cursor)
    // =========================================================================
    MouseArea {
        id: mapMouseArea

        property real lastMouseX: 0
        property real lastMouseY: 0
        property bool isDragging: false
        property real dragDeltaX: 0
        property real dragDeltaY: 0

        anchors.fill: parent
        enabled: mapRoot.visible
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton
        z: 5
        // Hide OS cursor when inside map so the sleek crosshair reticle acts as cursor!
        cursorShape: isDragging ? Qt.ClosedHandCursor : Qt.BlankCursor
        onPressed: function(mouse) {
            lastMouseX = mouse.x;
            lastMouseY = mouse.y;
            dragDeltaX = 0;
            dragDeltaY = 0;
            isDragging = true;
        }
        onPositionChanged: function(mouse) {
            if (isDragging && (mouse.buttons & Qt.LeftButton)) {
                var dx = mouse.x - lastMouseX;
                var dy = mouse.y - lastMouseY;
                lastMouseX = mouse.x;
                lastMouseY = mouse.y;
                dragDeltaX += dx;
                dragDeltaY += dy;
                // Threshold commit to maintain seamless boundless panning
                if (Math.abs(dragDeltaX) > 80 || Math.abs(dragDeltaY) > 80) {
                    var cX = dragDeltaX;
                    var cY = dragDeltaY;
                    dragDeltaX = 0;
                    dragDeltaY = 0;
                    mapRoot.panBy(cX, cY);
                }
            } else if (!isDragging) {
                mapRoot.handleHover(mouse.x, mouse.y);
            }
        }
        onReleased: function(mouse) {
            if (isDragging) {
                isDragging = false;
                var tX = dragDeltaX;
                var tY = dragDeltaY;
                dragDeltaX = 0;
                dragDeltaY = 0;
                if (Math.abs(tX) > 0.5 || Math.abs(tY) > 0.5)
                    mapRoot.panBy(tX, tY);

            }
        }
        onWheel: function(wheel) {
            var delta = wheel.angleDelta.y > 0 ? 0.25 : -0.25;
            mapRoot.zoomAt(wheel.x, wheel.y, delta);
        }
        onDoubleClicked: function(mouse) {
            mapRoot.zoomAt(mouse.x, mouse.y, 0.4);
        }
        onEntered: mapRoot.cursorInside = true
        onExited: {
            if (!isDragging)
                mapRoot.cursorInside = false;

        }
    }

    // =========================================================================
    // 8. TACTILE ON-SCREEN MAP CONTROLS (Zero Emojis)
    // =========================================================================
    Item {
        id: mapControls

        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 18
        width: controlsRow.implicitWidth
        height: 32
        z: 8

        Rectangle {
            anchors.fill: parent
            radius: 3
            color: Theme.frameBase
            border.color: Theme.accentBrass
            border.width: 1
            opacity: 0.95

            RowLayout {
                id: controlsRow

                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 8

                // 1. Reset View
                Rectangle {
                    width: 24
                    height: 22
                    radius: 2
                    color: resetMouse.containsMouse ? Theme.accentBrass : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "⟲"
                        color: resetMouse.containsMouse ? Theme.frameBase : Theme.inkPrimary
                        font.pixelSize: 13
                        font.bold: true
                    }

                    MouseArea {
                        id: resetMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mapRoot.resetView()
                    }

                }

                Rectangle {
                    width: 1
                    height: 16
                    color: Theme.frameBorder
                    opacity: 0.4
                }

                // 2. Zoom In (+)
                Rectangle {
                    width: 22
                    height: 22
                    radius: 2
                    color: zoomInMouse.containsMouse ? Theme.accentBrass : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "+"
                        color: zoomInMouse.containsMouse ? Theme.frameBase : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        font.bold: true
                    }

                    MouseArea {
                        id: zoomInMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mapRoot.zoomAt(mapRoot.width / 2, mapRoot.height / 2, 0.35)
                    }

                }

                // 3. Zoom Out (−)
                Rectangle {
                    width: 22
                    height: 22
                    radius: 2
                    color: zoomOutMouse.containsMouse ? Theme.accentBrass : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: "−"
                        color: zoomOutMouse.containsMouse ? Theme.frameBase : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 14
                        font.bold: true
                    }

                    MouseArea {
                        id: zoomOutMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: mapRoot.zoomAt(mapRoot.width / 2, mapRoot.height / 2, -0.35)
                    }

                }

                Rectangle {
                    width: 1
                    height: 16
                    color: Theme.frameBorder
                    opacity: 0.4
                }

                // 4. Day / Night Solar Toggle
                Rectangle {
                    height: 22
                    implicitWidth: termTxt.implicitWidth + 10
                    radius: 2
                    color: termMouse.containsMouse ? (Theme.darkMode ? "#2a241e" : "#e6d7b5") : (mapRoot.showTerminator ? "rgba(200, 155, 60, 0.15)" : "transparent")
                    border.color: mapRoot.showTerminator ? Theme.accentBrass : "transparent"
                    border.width: 1

                    Text {
                        id: termTxt

                        anchors.centerIn: parent
                        text: mapRoot.showTerminator ? "SOLAR ON" : "SOLAR OFF"
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    MouseArea {
                        id: termMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            mapRoot.showTerminator = !mapRoot.showTerminator;
                            mapRoot.requestMapPaint();
                        }
                    }

                }

                Rectangle {
                    width: 1
                    height: 16
                    color: Theme.frameBorder
                    opacity: 0.4
                }

                // 5. Grids Toggle
                Rectangle {
                    height: 22
                    implicitWidth: gridTxt.implicitWidth + 10
                    radius: 2
                    color: gridMouse.containsMouse ? (Theme.darkMode ? "#2a241e" : "#e6d7b5") : (mapRoot.showGraticule ? "rgba(200, 155, 60, 0.15)" : "transparent")
                    border.color: mapRoot.showGraticule ? Theme.accentBrass : "transparent"
                    border.width: 1

                    Text {
                        id: gridTxt

                        anchors.centerIn: parent
                        text: mapRoot.showGraticule ? "GRID ON" : "GRID OFF"
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    MouseArea {
                        id: gridMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            mapRoot.showGraticule = !mapRoot.showGraticule;
                            mapRoot.requestMapPaint();
                        }
                    }

                }

            }

        }

    }

    // =========================================================================
    // 9. TACTILE CARTOGRAPHER'S HUD (Emoji ONLY in Flag)
    // =========================================================================
    Item {
        id: hudContainer

        property real targetX: mapMouseArea.mouseX + 28
        property real targetY: mapMouseArea.mouseY + 28

        z: 10
        visible: mapRoot.cursorInside && !mapMouseArea.isDragging
        opacity: visible ? 1 : 0
        x: Math.max(10, Math.min(mapRoot.width - hudCard.width - 15, targetX > (mapRoot.width - hudCard.width - 25) ? (mapMouseArea.mouseX - hudCard.width - 28) : targetX))
        y: Math.max(10, Math.min(mapRoot.height - hudCard.height - 15, targetY > (mapRoot.height - hudCard.height - 25) ? (mapMouseArea.mouseY - hudCard.height - 28) : targetY))

        Rectangle {
            id: hudCard

            width: 270
            height: hudContent.implicitHeight + 22
            radius: 3
            color: Theme.frameBase
            border.color: Theme.accentBrass
            border.width: 1.2

            Rectangle {
                anchors.fill: parent
                anchors.margins: -1
                radius: 4
                color: "transparent"
                border.color: Theme.darkMode ? "rgba(0,0,0,0.6)" : "rgba(60,40,20,0.3)"
                border.width: 1
                z: -1
            }

            ColumnLayout {
                id: hudContent

                anchors.fill: parent
                anchors.margins: 10
                spacing: 5

                // Header: Sovereign Country Flag (ONLY place emoji is used) + Name
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: mapRoot.hoveredCountry ? mapRoot.hoveredCountry.flag : ""
                        visible: text !== ""
                        font.pixelSize: 20
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        Text {
                            Layout.fillWidth: true
                            elide: Text.ElideRight
                            text: mapRoot.hoveredCountry ? mapRoot.hoveredCountry.name : "INTERNATIONAL WATERS"
                            color: Theme.accentBrass
                            font.family: Theme.fontTitle
                            font.pixelSize: 12
                            font.bold: true
                            font.letterSpacing: 0.5
                        }

                        Text {
                            text: mapRoot.hoveredCountry ? (mapRoot.hoveredCountry.capital + " • " + mapRoot.hoveredCountry.continent) : "Global Ocean Basin"
                            color: Theme.inkSecondary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 9
                            font.italic: true
                        }

                    }

                }

                // Fine Divider
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 1
                    color: Theme.frameBorder
                    opacity: 0.4
                }

                // Metric 1: Realtime Local Time + Time Zone
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "TIME:"
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    Text {
                        text: mapRoot.localTimeStr
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.bold: true
                    }

                    Text {
                        text: "(" + mapRoot.localTzStr + ")"
                        color: Theme.inkSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                    }

                }

                // Metric 2: Solar Lighting State (No emojis)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "SOLAR:"
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    Text {
                        text: mapRoot.dayNightStatus
                        color: (mapRoot.solarElevationAtCursor > 0) ? Theme.accentBrass : Theme.accentSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                }

                // Metric 3: Coordinates & Zoom (No emojis)
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: "COORD:"
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                    Text {
                        property real absLat: Math.abs(mapRoot.cursorLat)
                        property real absLon: Math.abs(mapRoot.cursorLon)
                        property int latDeg: Math.floor(absLat)
                        property int latMin: Math.floor((absLat - latDeg) * 60)
                        property int lonDeg: Math.floor(absLon)
                        property int lonMin: Math.floor((absLon - lonDeg) * 60)

                        text: latDeg + "°" + (latMin < 10 ? "0" : "") + latMin + "′ " + (mapRoot.cursorLat >= 0 ? "N" : "S") + " • " + lonDeg + "°" + (lonMin < 10 ? "0" : "") + lonMin + "′ " + (mapRoot.cursorLon >= 0 ? "E" : "W")
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: "z" + mapRoot.zoom.toFixed(1)
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                }

            }

        }

        Behavior on opacity {
            NumberAnimation {
                duration: 150
            }

        }

    }

}
