import QtQuick
import Quickshell
pragma Singleton

QtObject {
    // ================= 2. AUTHENTIC ARCHITECTURAL BLUEPRINT (CYANOTYPE LINEN — NO NEON) =================
    // ================= 3. ALCHEMIST GRIMOIRE (MEDIEVAL ILLUMINATED MANUSCRIPT — NO NEON) =================
    // ================= 4. TOPOGRAPHIC SURVEYOR (FIELD CARTOGRAPHY & ELEVATION CONTOURS) =================
    // ================= 5. CELESTIAL STAR ATLAS (ASTRONOMICAL NIGHT CARTOGRAPHY) =================
    // ================= 6. PATENT DRAFTSMAN (19TH-CENTURY MECHANICAL SCHEMATICS) =================
    // ================= 7. DEEP OCEAN (ABYSSAL HYDROTHERMAL NAUTICAL) =================
    // ================= 8. ROSÉ PINE & ROSÉ PINE DAWN =================
    // ================= 9. TOKYO NIGHT (NIGHT DRAFTING & STORM BLUEPRINT) =================
    // ================= 10. NORDIC HYDROGRAPHIC (ARCTIC SEA CHART) =================
    // ================= 11. CHARCOAL & CARBON (DEEP GRAPHITE DRAFTING) =================
    // ================= 12. AMOLED VOID (TRUE PURE BLACK) =================

    id: themeRoot

    // Screen and Geometry properties
    property real screenWidth: 1920
    property real screenHeight: 1080
    property real frameThickness: 40
    property int gridColumns: 16
    property int gridRows: 9
    property int microSubdivisions: 4
    readonly property real innerWidth: Math.max(100, screenWidth - (2 * frameThickness))
    readonly property real innerHeight: Math.max(100, screenHeight - (2 * frameThickness))
    readonly property real cellWidth: innerWidth / gridColumns
    readonly property real cellHeight: innerHeight / gridRows
    // Theming state
    property string activeThemeId: "deep_ocean"
    property bool darkMode: true
    property real textureRoughness: 0.45
    property bool showGridLines: true
    property real gridLineOpacity: 0.22
    property string wallpaperPath: ""
    property real wallpaperOpacity: 0.75
    property bool showWorldMap: true
    // Matugen dynamic theming state
    property bool matugenEnabled: false
    property string matugenMode: "scheme-tonal-spot" // scheme-tonal-spot, scheme-vibrant, scheme-neutral, scheme-content, scheme-expressive
    // System Live Shared State (Fed by carto-system-monitor)
    property string systemSsid: "HiFi"
    property string systemBt: "No Device"
    property string systemDisk: "7.2G"
    property string systemCpuTemp: "60°C"
    property string systemGpuTemp: "55°C"
    property string systemNetDown: "0K"
    property string systemNetUp: "0K"
    property string systemWeather: "☀️ 29°C 1011hPa"
    property string systemAudioSink: "Headphones"
    property string systemAudioSinkIcon: "󰋋"
    property bool nightLightActive: false
    property string systemCoords: "23°01′39″ N · 72°35′13″ E"
    property bool screenRecordingActive: false
    property string screenRecordingTime: "00:00"
    property string systemUptime: "3h 48m"
    property string systemLocalIp: "192.168.31.91"
    property string systemRefreshRate: "120Hz"
    property string systemKernel: "7.1.6-arch"
    // Font Loaders for exact Google Fonts requested
    property FontLoader fontLoaderBlackletter
    property FontLoader fontLoaderTitle
    property FontLoader fontLoaderHandwritten
    // Typography:
    readonly property string fontBlackletter: fontLoaderBlackletter.name !== "" ? fontLoaderBlackletter.name : "UnifrakturMaguntia"
    readonly property string fontTitle: fontLoaderTitle.name !== "" ? fontLoaderTitle.name : "Cinzel"
    readonly property string fontHandwritten: fontLoaderHandwritten.name !== "" ? fontLoaderHandwritten.name : "Indie Flower"
    readonly property string fontMono: "FiraCode Nerd Font Mono"
    readonly property string fontDisplay: fontTitle
    // Paper Textures
    readonly property string texturePath: darkMode ? Qt.resolvedUrl("assets/textures/parchment_dark.png") : Qt.resolvedUrl("assets/textures/parchment_light.png")
    // Colors - Active Palette
    property color paperBase: darkMode ? "#191613" : "#F5EEDB"
    property color paperSecondary: darkMode ? "#231F1A" : "#EADFBE"
    property color frameBase: darkMode ? "#201B16" : "#E4D6B0"
    property color frameBorder: darkMode ? "#736452" : "#3C2E21"
    property color inkPrimary: darkMode ? "#E2D7C3" : "#261C14"
    property color inkSecondary: darkMode ? "#A99C88" : "#5C4D3C"
    property color inkMuted: darkMode ? "#756A59" : "#8A7966"
    property color gridLines: darkMode ? "#E2D7C3" : "#5C4D3C"
    property color accentBrass: darkMode ? "#D8A243" : "#C59235"
    property color accentSecondary: darkMode ? "#44708E" : "#2A4B63"
    property color accentAlert: darkMode ? "#C44546" : "#9E2A2B"
    property color accentSuccess: darkMode ? "#5C9963" : "#3D6E42"
    property color selectionBg: darkMode ? "#362F27" : "#DCCBA2"
    // Active Drawer State ("" or "wifi", "bluetooth", "media", "utilities", "notifications", "power", "launcher", "settings", "powerprofile", "theme")
    property string activeDrawer: ""
    // Configuration persistence state
    property bool configLoaded: false

    function toggleDrawer(name) {
        if (activeDrawer === name)
            activeDrawer = "";
        else
            activeDrawer = name;
    }

    function closeDrawers() {
        activeDrawer = "";
    }

    function toggleDarkMode() {
        darkMode = !darkMode;
        applyPalette();
    }

    function setTheme(themeId) {
        activeThemeId = themeId;
        applyPalette();
    }

    function syncWorkspaceGap() {
        var gap = -Math.round(frameThickness * 2);
        Quickshell.execDetached(["hyprctl", "keyword", "general:gaps_workspaces", "" + gap]);
    }

    function queueSaveConfig() {
        if (!configLoaded)
            return ;

        saveConfigTimer.restart();
    }

    function loadConfig() {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200 || xhr.responseText.length > 0) {
                    try {
                        var cfg = JSON.parse(xhr.responseText);
                        applyConfig(cfg);
                        return ;
                    } catch (e) {
                        console.warn("[Theme] Error parsing config.json:", e);
                    }
                }
                configLoaded = true;
                applyPalette();
                syncWorkspaceGap();
            }
        };
        xhr.open("GET", "file:///home/parv/.config/carto/config.json");
        xhr.send();
    }

    function applyConfig(cfg) {
        if (!cfg) {
            configLoaded = true;
            applyPalette();
            syncWorkspaceGap();
            return ;
        }
        var geom = cfg.geometry || {
        };
        var thm = cfg.theming || {
        };
        if (geom.frameThickness !== undefined)
            frameThickness = geom.frameThickness;

        if (geom.gridColumns !== undefined)
            gridColumns = geom.gridColumns;

        if (geom.gridRows !== undefined)
            gridRows = geom.gridRows;

        if (geom.microGridSubdivisions !== undefined)
            microSubdivisions = geom.microGridSubdivisions;

        if (geom.showGridLines !== undefined)
            showGridLines = geom.showGridLines;

        if (geom.gridLineOpacity !== undefined)
            gridLineOpacity = geom.gridLineOpacity;

        if (thm.activeTheme !== undefined)
            activeThemeId = thm.activeTheme;

        if (thm.darkMode !== undefined)
            darkMode = thm.darkMode;

        if (thm.textureRoughness !== undefined)
            textureRoughness = thm.textureRoughness;

        if (thm.wallpaperPath !== undefined)
            wallpaperPath = thm.wallpaperPath;

        if (thm.wallpaperOpacity !== undefined)
            wallpaperOpacity = thm.wallpaperOpacity;

        if (thm.showWorldMap !== undefined)
            showWorldMap = thm.showWorldMap;

        if (thm.matugenEnabled !== undefined)
            matugenEnabled = thm.matugenEnabled;

        if (thm.matugenMode !== undefined)
            matugenMode = thm.matugenMode;

        applyPalette();
        syncWorkspaceGap();
        configLoaded = true;
    }

    function runMatugen() {
        var wall = wallpaperPath !== "" ? wallpaperPath : "/home/parv/Pictures/Wallpapers";
        var cmd = "/usr/bin/matugen image \"" + wall + "\" -m " + matugenMode + " --json hex";
        console.log("Running Matugen:", cmd);
        Quickshell.execDetached(["bash", "-c", cmd + " > /tmp/matugen-carto.json 2>&1 && /home/parv/.local/bin/carto-apply-matugen || true"]);
    }

    function applyPalette() {
        // ================= 1. ANTIQUE NAUTICAL (MARITIME CARTOGRAPHY) =================
        if (activeThemeId === "nautical") {
            if (!darkMode) {
                paperBase = "#F5EEDB";
                paperSecondary = "#EADFBE";
                frameBase = "#E4D6B0";
                frameBorder = "#3C2E21";
                inkPrimary = "#261C14";
                inkSecondary = "#5C4D3C";
                inkMuted = "#8A7966";
                gridLines = "#5C4D3C";
                accentBrass = "#C59235";
                accentSecondary = "#2A4B63";
                accentAlert = "#9E2A2B";
                accentSuccess = "#3D6E42";
                selectionBg = "#DCCBA2";
            } else {
                paperBase = "#191613";
                paperSecondary = "#231F1A";
                frameBase = "#201B16";
                frameBorder = "#736452";
                inkPrimary = "#E2D7C3";
                inkSecondary = "#A99C88";
                inkMuted = "#756A59";
                gridLines = "#E2D7C3";
                accentBrass = "#D8A243";
                accentSecondary = "#44708E";
                accentAlert = "#C44546";
                accentSuccess = "#5C9963";
                selectionBg = "#362F27";
            }
        } else if (activeThemeId === "blueprint") {
            if (!darkMode) {
                // Light: Sun-bleached cyanotype drafting paper & Prussian blue ruling ink
                paperBase = "#E8EEF3";
                paperSecondary = "#DBE5EC";
                frameBase = "#D1DEE6";
                frameBorder = "#1B324B";
                inkPrimary = "#13273D";
                inkSecondary = "#2C4A6B";
                inkMuted = "#5A7799";
                gridLines = "#2C4A6B";
                accentBrass = "#B07026";
                accentSecondary = "#20496E";
                accentAlert = "#9E3838";
                accentSuccess = "#2E6B56";
                selectionBg = "#BDD1E0";
            } else {
                // Dark: Real Prussian Blue cyanotype linen & soft drafting chalk white lines
                paperBase = "#0D1E30";
                paperSecondary = "#13283E";
                frameBase = "#112236";
                frameBorder = "#4B6D90";
                inkPrimary = "#DEE8F1";
                inkSecondary = "#8FAFCF";
                inkMuted = "#5B7B9E";
                gridLines = "#8FAFCF";
                accentBrass = "#C88E38";
                accentSecondary = "#628CB5";
                accentAlert = "#B04848";
                accentSuccess = "#3E8A72";
                selectionBg = "#1C3652";
            }
        } else if (activeThemeId === "grimoire") {
            if (!darkMode) {
                // Light: Aged illuminated calfskin folio & soot ink with cinnabar marks
                paperBase = "#F2EBE0";
                paperSecondary = "#E4D9C9";
                frameBase = "#DDD0BE";
                frameBorder = "#36271D";
                inkPrimary = "#2A1F18";
                inkSecondary = "#5E4636";
                inkMuted = "#8A6E59";
                gridLines = "#5E4636";
                accentBrass = "#B88424";
                accentSecondary = "#523B56";
                accentAlert = "#8A2323";
                accentSuccess = "#355E38";
                selectionBg = "#D4C2AB";
            } else {
                // Dark: Scorched pitch folio & illuminated bone dust ink
                paperBase = "#161311";
                paperSecondary = "#201B18";
                frameBase = "#1D1815";
                frameBorder = "#685344";
                inkPrimary = "#DCD0BD";
                inkSecondary = "#A4927E";
                inkMuted = "#736454";
                gridLines = "#DCD0BD";
                accentBrass = "#CC9F36";
                accentSecondary = "#7E5C77";
                accentAlert = "#A83636";
                accentSuccess = "#4A7A50";
                selectionBg = "#302621";
            }
        } else if (activeThemeId === "surveyor") {
            if (!darkMode) {
                // Light: Field-book vellum & contour elevation sepia with surveyor pine
                paperBase = "#EAE6D8";
                paperSecondary = "#DCD6C4";
                frameBase = "#D4CDBC";
                frameBorder = "#3A3326";
                inkPrimary = "#2C261B";
                inkSecondary = "#4C4435";
                inkMuted = "#776D5B";
                gridLines = "#4C4435";
                accentBrass = "#B48226";
                accentSecondary = "#3A553D";
                accentAlert = "#943434";
                accentSuccess = "#365E3C";
                selectionBg = "#C8BFAB";
            } else {
                // Dark: Night surveying map & bone elevation contours
                paperBase = "#141714";
                paperSecondary = "#1C201C";
                frameBase = "#191D19";
                frameBorder = "#5B6858";
                inkPrimary = "#D2D8CB";
                inkSecondary = "#94A18E";
                inkMuted = "#667361";
                gridLines = "#D2D8CB";
                accentBrass = "#C6983A";
                accentSecondary = "#4E6E52";
                accentAlert = "#A84242";
                accentSuccess = "#4A8253";
                selectionBg = "#272E27";
            }
        } else if (activeThemeId === "celestial") {
            if (!darkMode) {
                // Light: Celestial chart parchment & star catalog iron gall ink
                paperBase = "#EDE7DE";
                paperSecondary = "#E0D7CB";
                frameBase = "#D8CFC2";
                frameBorder = "#232A36";
                inkPrimary = "#1C2330";
                inkSecondary = "#3B485E";
                inkMuted = "#687791";
                gridLines = "#3B485E";
                accentBrass = "#B8882E";
                accentSecondary = "#2A3E59";
                accentAlert = "#963838";
                accentSuccess = "#2E6458";
                selectionBg = "#CBC1B2";
            } else {
                // Dark: Astral midnight canvas & starlight chalk rulings
                paperBase = "#0D1118";
                paperSecondary = "#141B24";
                frameBase = "#111720";
                frameBorder = "#4B5973";
                inkPrimary = "#DCE2EE";
                inkSecondary = "#8D9CB6";
                inkMuted = "#5A6982";
                gridLines = "#8D9CB6";
                accentBrass = "#DEAA3A";
                accentSecondary = "#52688A";
                accentAlert = "#B04545";
                accentSuccess = "#3B7D6E";
                selectionBg = "#1C2432";
            }
        } else if (activeThemeId === "draftsman") {
            if (!darkMode) {
                // Light: Warm technical linen & raw umber mechanical drafting rulings
                paperBase = "#EFE8DC";
                paperSecondary = "#E1D7C6";
                frameBase = "#D8CDBA";
                frameBorder = "#36271A";
                inkPrimary = "#291D13";
                inkSecondary = "#574433";
                inkMuted = "#826D59";
                gridLines = "#574433";
                accentBrass = "#B27D2C";
                accentSecondary = "#4B443B";
                accentAlert = "#943030";
                accentSuccess = "#3E6645";
                selectionBg = "#C8BBA7";
            } else {
                // Dark: Carbon transfer draft paper & mechanical bronze
                paperBase = "#171411";
                paperSecondary = "#211D19";
                frameBase = "#1E1A16";
                frameBorder = "#695847";
                inkPrimary = "#E2D6C5";
                inkSecondary = "#A49480";
                inkMuted = "#736453";
                gridLines = "#E2D6C5";
                accentBrass = "#C69038";
                accentSecondary = "#6D6357";
                accentAlert = "#A83C3C";
                accentSuccess = "#4F7D57";
                selectionBg = "#2E2721";
            }
        } else if (activeThemeId === "deep_ocean") {
            if (!darkMode) {
                // Light: Oceanic nautical chart paper, pelagic navy ink, navigational brass
                paperBase = "#EDF4F9";
                paperSecondary = "#DCE9F3";
                frameBase = "#CFE1EE";
                frameBorder = "#1D4E89";
                inkPrimary = "#0C2340";
                inkSecondary = "#1E4C7A";
                inkMuted = "#4D79A2";
                gridLines = "#0F4C5C";
                accentBrass = "#C68A1B";
                accentSecondary = "#0284C7";
                accentAlert = "#B91C1C";
                accentSuccess = "#047857";
                selectionBg = "#BAD4E7";
            } else {
                // Dark: Trench abyss, bioluminescent cyan rulings, hydrothermal gold
                paperBase = "#03071E";
                paperSecondary = "#0A192F";
                frameBase = "#071424";
                frameBorder = "#1A3B5C";
                inkPrimary = "#E0F2FE";
                inkSecondary = "#7DD3FC";
                inkMuted = "#387193";
                gridLines = "#00F5D4";
                accentBrass = "#FFB703";
                accentSecondary = "#00F5D4";
                accentAlert = "#E63946";
                accentSuccess = "#10B981";
                selectionBg = "#13304A";
            }
        } else if (activeThemeId === "rose_pine") {
            if (!darkMode) {
                // Light: Rosé Pine Dawn
                paperBase = "#faf4ed";
                paperSecondary = "#fffaf3";
                frameBase = "#f2e9de";
                frameBorder = "#cecacd";
                inkPrimary = "#575279";
                inkSecondary = "#797593";
                inkMuted = "#9893a5";
                gridLines = "#56949f";
                accentBrass = "#ea9d34";
                accentSecondary = "#d7827e";
                accentAlert = "#b4637a";
                accentSuccess = "#286983";
                selectionBg = "#e4dfdb";
            } else {
                // Dark: Rosé Pine Main
                paperBase = "#191724";
                paperSecondary = "#1f1d2e";
                frameBase = "#211e30";
                frameBorder = "#403d52";
                inkPrimary = "#e0def4";
                inkSecondary = "#908caa";
                inkMuted = "#6e6a86";
                gridLines = "#9ccfd8";
                accentBrass = "#f6c177";
                accentSecondary = "#ebbcba";
                accentAlert = "#eb6f92";
                accentSuccess = "#31748f";
                selectionBg = "#2a283e";
            }
        } else if (activeThemeId === "tokyo_night") {
            if (!darkMode) {
                // Light: Day drafting sheet & sumi ink
                paperBase = "#e1e2e7";
                paperSecondary = "#d5d6db";
                frameBase = "#cbccd1";
                frameBorder = "#343b58";
                inkPrimary = "#3760bf";
                inkSecondary = "#6172b0";
                inkMuted = "#8990b3";
                gridLines = "#2e7de9";
                accentBrass = "#8c6c3e";
                accentSecondary = "#9854f1";
                accentAlert = "#f52a65";
                accentSuccess = "#587539";
                selectionBg = "#b4b5bc";
            } else {
                // Dark: Tokyo Night drafting board & lantern gold
                paperBase = "#1a1b26";
                paperSecondary = "#24283b";
                frameBase = "#1f2335";
                frameBorder = "#414868";
                inkPrimary = "#c0caf5";
                inkSecondary = "#9aa5ce";
                inkMuted = "#565f89";
                gridLines = "#7aa2f7";
                accentBrass = "#e0af68";
                accentSecondary = "#bb9af7";
                accentAlert = "#f7768e";
                accentSuccess = "#9ece6a";
                selectionBg = "#283457";
            }
        } else if (activeThemeId === "nordic_chart") {
            if (!darkMode) {
                // Light: Snow Storm & Polar Night
                paperBase = "#eceff4";
                paperSecondary = "#e5e9f0";
                frameBase = "#d8dee9";
                frameBorder = "#4c566a";
                inkPrimary = "#2e3440";
                inkSecondary = "#3b4252";
                inkMuted = "#616e88";
                gridLines = "#5e81ac";
                accentBrass = "#d08770";
                accentSecondary = "#88c0d0";
                accentAlert = "#bf616a";
                accentSuccess = "#a3be8c";
                selectionBg = "#cdd4df";
            } else {
                // Dark: Deep Polar Sea & Frost Gold
                paperBase = "#2e3440";
                paperSecondary = "#3b4252";
                frameBase = "#353b49";
                frameBorder = "#4c566a";
                inkPrimary = "#eceff4";
                inkSecondary = "#d8dee9";
                inkMuted = "#616e88";
                gridLines = "#88c0d0";
                accentBrass = "#ebcb8b";
                accentSecondary = "#81a1c1";
                accentAlert = "#bf616a";
                accentSuccess = "#a3be8c";
                selectionBg = "#434c5e";
            }
        } else if (activeThemeId === "charcoal") {
            if (!darkMode) {
                // Light: Graphite sketch on bleached cotton paper
                paperBase = "#EAEBEE";
                paperSecondary = "#DCDEE2";
                frameBase = "#D4D6DB";
                frameBorder = "#282A2F";
                inkPrimary = "#18191C";
                inkSecondary = "#454850";
                inkMuted = "#757984";
                gridLines = "#454850";
                accentBrass = "#B38228";
                accentSecondary = "#344B5E";
                accentAlert = "#9E2A2B";
                accentSuccess = "#2D6A4F";
                selectionBg = "#C6C8CE";
            } else {
                // Dark: Deeper charcoal obsidian vellum (#0B0C0E) & bone chalk rulings
                paperBase = "#0B0C0E";
                paperSecondary = "#111316";
                frameBase = "#0E1012";
                frameBorder = "#2D3038";
                inkPrimary = "#E4E6EB";
                inkSecondary = "#9CA0AB";
                inkMuted = "#5B606D";
                gridLines = "#525763";
                accentBrass = "#E5B85C";
                accentSecondary = "#53738F";
                accentAlert = "#D44C4C";
                accentSuccess = "#4FA869";
                selectionBg = "#1D2026";
            }
        } else if (activeThemeId === "amoled") {
            if (!darkMode) {
                // Light: High contrast paper
                paperBase = "#FFFFFF";
                paperSecondary = "#F4F5F7";
                frameBase = "#EDEDF0";
                frameBorder = "#222224";
                inkPrimary = "#101012";
                inkSecondary = "#404044";
                inkMuted = "#707076";
                gridLines = "#303035";
                accentBrass = "#B38228";
                accentSecondary = "#2563EB";
                accentAlert = "#DC2626";
                accentSuccess = "#16A34A";
                selectionBg = "#DCDDE2";
            } else {
                // Dark: True pure pitch black (#000000) AMOLED & sharp starlight white ink
                paperBase = "#000000";
                paperSecondary = "#0A0A0C";
                frameBase = "#050506";
                frameBorder = "#242428";
                inkPrimary = "#FFFFFF";
                inkSecondary = "#A6A6AC";
                inkMuted = "#585860";
                gridLines = "#3A3A42";
                accentBrass = "#F59E0B";
                accentSecondary = "#38BDF8";
                accentAlert = "#EF4444";
                accentSuccess = "#10B981";
                selectionBg = "#16161A";
            }
        }
        var themePayload = {
            "mode": darkMode ? "dark" : "light",
            "themeId": activeThemeId,
            "paperBase": "" + paperBase,
            "paperSecondary": "" + paperSecondary,
            "frameBase": "" + frameBase,
            "frameBorder": "" + frameBorder,
            "inkPrimary": "" + inkPrimary,
            "inkSecondary": "" + inkSecondary,
            "inkMuted": "" + inkMuted,
            "accentBrass": "" + accentBrass,
            "accentSecondary": "" + accentSecondary,
            "accentAlert": "" + accentAlert,
            "accentSuccess": "" + accentSuccess,
            "selectionBg": "" + selectionBg
        };
        Quickshell.execDetached(["/home/parv/.local/bin/carto-set-mode", JSON.stringify(themePayload)]);
    }

    onFrameThicknessChanged: {
        syncWorkspaceGap();
        queueSaveConfig();
    }
    onGridColumnsChanged: queueSaveConfig()
    onGridRowsChanged: queueSaveConfig()
    onMicroSubdivisionsChanged: queueSaveConfig()
    onShowGridLinesChanged: queueSaveConfig()
    onGridLineOpacityChanged: queueSaveConfig()
    onActiveThemeIdChanged: queueSaveConfig()
    onDarkModeChanged: queueSaveConfig()
    onTextureRoughnessChanged: queueSaveConfig()
    onWallpaperPathChanged: queueSaveConfig()
    onWallpaperOpacityChanged: queueSaveConfig()
    onShowWorldMapChanged: queueSaveConfig()
    onMatugenEnabledChanged: queueSaveConfig()
    onMatugenModeChanged: queueSaveConfig()
    Component.onCompleted: {
        loadConfig();
    }

    property Timer saveConfigTimer: Timer {
        id: saveConfigTimer

        interval: 350
        repeat: false
        onTriggered: {
            if (!themeRoot.configLoaded)
                return ;

            var cfg = {
                "geometry": {
                    "frameThickness": themeRoot.frameThickness,
                    "gridColumns": themeRoot.gridColumns,
                    "gridRows": themeRoot.gridRows,
                    "microGridSubdivisions": themeRoot.microSubdivisions,
                    "showGridLines": themeRoot.showGridLines,
                    "gridLineOpacity": themeRoot.gridLineOpacity
                },
                "theming": {
                    "activeTheme": themeRoot.activeThemeId,
                    "darkMode": themeRoot.darkMode,
                    "textureRoughness": themeRoot.textureRoughness,
                    "wallpaperPath": themeRoot.wallpaperPath,
                    "wallpaperOpacity": themeRoot.wallpaperOpacity,
                    "showWorldMap": themeRoot.showWorldMap,
                    "matugenEnabled": themeRoot.matugenEnabled,
                    "matugenMode": themeRoot.matugenMode
                },
                "hardware": {
                    "refreshRateNormal": 120,
                    "refreshRatePowerSave": 60,
                    "activePowerProfile": "balanced"
                }
            };
            var jsonStr = JSON.stringify(cfg, null, 2);
            Quickshell.execDetached(["/home/parv/.local/bin/carto-config", "save", jsonStr]);
        }
    }

    fontLoaderBlackletter: FontLoader {
        source: "assets/fonts/UnifrakturMaguntia.ttf"
    }

    fontLoaderTitle: FontLoader {
        source: "assets/fonts/Cinzel.ttf"
    }

    fontLoaderHandwritten: FontLoader {
        source: "assets/fonts/IndieFlower.ttf"
    }

}
