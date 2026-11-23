pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "."

// =============================================================================
// THEME — live shell state: geometry, active palette, system telemetry.
//
// Palettes are NOT defined here. They are loaded from config/themes/*.json by
// the Themes singleton; this file only applies the selected one.
// =============================================================================
QtObject {
    id: themeRoot

    // ---------------------------------------------------------------- paths
    readonly property string homeDir: Quickshell.env("HOME") || "/home"
    readonly property string configDir: homeDir + "/.config/carto"
    readonly property string configPath: configDir + "/config.json"
    readonly property string localBin: homeDir + "/.local/bin"
    readonly property string wallpaperDir: homeDir + "/Pictures/Wallpapers"

    // Set by the self test. Suppresses every outward effect (GTK theme rewrite,
    // hyprctl calls, matugen) so running the test cannot touch the live session.
    readonly property bool dryRun: (Quickshell.env("CARTO_NO_SIDE_EFFECTS") || "") !== ""

    // ------------------------------------------------------------- geometry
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

    // -------------------------------------------------------------- theming
    property string activeThemeId: "nautical"
    property bool darkMode: false
    property real textureRoughness: 0.45
    property bool showGridLines: true
    property real gridLineOpacity: 0.22
    property bool vignetteEnabled: true
    property string wallpaperPath: ""
    property real wallpaperOpacity: 0.75
    property bool showWorldMap: true

    // Matugen dynamic theming
    property bool matugenEnabled: false
    // scheme-tonal-spot | scheme-vibrant | scheme-neutral | scheme-content | scheme-expressive
    property string matugenMode: "scheme-tonal-spot"

    // ------------------------------------------------------------- hardware
    property int refreshRateNormal: 120
    property int refreshRatePowerSave: 60
    // Output name used for refresh-rate switching; discovered at runtime.
    property string primaryOutput: ""

    // ------------------------------- system telemetry (fed by the monitor) -
    property string systemSsid: ""
    property string systemBt: ""
    property string systemDisk: ""
    property string systemCpuTemp: ""
    property string systemGpuTemp: ""
    property string systemNetDown: "0K"
    property string systemNetUp: "0K"
    property string systemWeather: ""
    property string systemAudioSink: ""
    property string systemAudioSinkIcon: "󰓃"
    property bool nightLightActive: false
    property string systemCoords: ""
    property bool screenRecordingActive: false
    property string screenRecordingTime: "00:00"
    property string systemUptime: ""
    property string systemLocalIp: ""
    property string systemRefreshRate: ""
    property string systemKernel: ""
    property bool doNotDisturb: false

    // ----------------------------------------------------------- typography
    property FontLoader fontLoaderBlackletter
    property FontLoader fontLoaderTitle
    property FontLoader fontLoaderHandwritten
    readonly property string fontBlackletter: fontLoaderBlackletter.name !== "" ? fontLoaderBlackletter.name : "UnifrakturMaguntia"
    readonly property string fontTitle: fontLoaderTitle.name !== "" ? fontLoaderTitle.name : "Cinzel"
    readonly property string fontHandwritten: fontLoaderHandwritten.name !== "" ? fontLoaderHandwritten.name : "Indie Flower"
    // Configurable: must be a Nerd Font patched face for the frame icons.
    property string fontMono: "FiraCode Nerd Font Mono"
    readonly property string fontDisplay: fontTitle

    readonly property string texturePath: darkMode ? Qt.resolvedUrl("assets/textures/parchment_dark.png") : Qt.resolvedUrl("assets/textures/parchment_light.png")

    // ----------------------------------------------- active palette colors -
    // Assigned by applyPalette() from the Themes catalog.
    property color paperBase: Themes.fallbackPalette.paperBase
    property color paperSecondary: Themes.fallbackPalette.paperSecondary
    property color frameBase: Themes.fallbackPalette.frameBase
    property color frameBorder: Themes.fallbackPalette.frameBorder
    property color inkPrimary: Themes.fallbackPalette.inkPrimary
    property color inkSecondary: Themes.fallbackPalette.inkSecondary
    property color inkMuted: Themes.fallbackPalette.inkMuted
    property color gridLines: Themes.fallbackPalette.gridLines
    property color accentBrass: Themes.fallbackPalette.accentBrass
    property color accentSecondary: Themes.fallbackPalette.accentSecondary
    property color accentAlert: Themes.fallbackPalette.accentAlert
    property color accentSuccess: Themes.fallbackPalette.accentSuccess
    property color selectionBg: Themes.fallbackPalette.selectionBg

    // Readable ink to place on top of an accentBrass fill. Derived from the
    // accent's own luminance rather than a fixed pair of browns, so it stays
    // legible on every palette (a pale accent needs dark ink, and vice versa).
    readonly property real accentLuminance: (0.2126 * accentBrass.r) + (0.7152 * accentBrass.g) + (0.0722 * accentBrass.b)
    // The darkest and lightest colors this palette already contains.
    readonly property color paletteDark: darkMode ? paperBase : inkPrimary
    readonly property color paletteLight: darkMode ? inkPrimary : paperBase
    readonly property color onAccent: accentLuminance > 0.5 ? paletteDark : paletteLight
    readonly property color onAccentMuted: Qt.rgba(onAccent.r, onAccent.g, onAccent.b, 0.72)

    // ---------------------------------------------------------- drawer state
    // "" | wifi | bluetooth | media | notifications | power | launcher
    // | settings | powerprofile | theme
    property string activeDrawer: ""

    property bool configLoaded: false
    // Full parsed config file, kept so saving never drops keys we don't read.
    property var rawConfig: ({})

    // ------------------------------------------------------------ launching --
    // Dock entries from config.json (`dock.pinnedApps`), each with an `exec`
    // that may list fallbacks as "ghostty || foot || kitty".
    property var pinnedApps: []

    // Run the first command in an "a || b || c" fallback chain that exists.
    function launchExec(exec) {
        if (!exec || exec.length === 0)
            return ;

        if (dryRun)
            return ;

        var parts = String(exec).split("||");
        var chain = [];
        for (var i = 0; i < parts.length; i++) {
            var cmd = parts[i].trim();
            if (cmd.length > 0)
                chain.push("command -v " + cmd.split(" ")[0] + " >/dev/null 2>&1 && exec " + cmd);

        }
        if (chain.length === 0)
            return ;

        Quickshell.execDetached(["sh", "-c", chain.join("; ")]);
    }

    function appByName(name) {
        for (var i = 0; i < pinnedApps.length; i++) {
            if (pinnedApps[i] && pinnedApps[i].name === name)
                return pinnedApps[i];

        }
        return null;
    }

    // Run one of the carto-* helper scripts from ~/.local/bin.
    function runTool(name, args) {
        if (dryRun)
            return ;

        var argv = [localBin + "/" + name];
        for (var i = 0; i < (args ? args.length : 0); i++) argv.push(String(args[i]));
        Quickshell.execDetached(argv);
    }

    // External rofi launcher, using the Carto rasi theme when it is installed.
    function launchRofi() {
        if (dryRun)
            return ;

        Quickshell.execDetached(["sh", "-c", 'theme="$HOME/.config/rofi/carto.rasi"; if [ -f "$theme" ]; then exec rofi -show drun -theme "$theme"; else exec rofi -show drun; fi']);
    }

    function launchClipboard() {
        if (dryRun)
            return ;

        Quickshell.execDetached(["sh", "-c", 'theme="$HOME/.config/rofi/carto.rasi"; args=""; [ -f "$theme" ] && args="-theme $theme"; cliphist list | rofi -dmenu -p Clipboard $args | cliphist decode | wl-copy']);
    }

    function launchTerminal() {
        var app = appByName("Terminal");
        launchExec(app ? app.exec : "ghostty || foot || kitty || alacritty || xterm");
    }

    function toggleDrawer(name) {
        activeDrawer = (activeDrawer === name) ? "" : name;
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
        if (dryRun)
            return ;

        var gap = -Math.round(frameThickness * 2);
        Quickshell.execDetached(["hyprctl", "keyword", "general:gaps_workspaces", "" + gap]);
    }

    // ------------------------------------------------------------- palette --
    function applyPalette() {
        if (!Themes.has(activeThemeId) && Themes.order.length > 0) {
            console.warn("[Theme] Unknown theme id:", activeThemeId, "- falling back to", Themes.order[0]);
            activeThemeId = Themes.order[0];
        }
        var pal = Themes.palette(activeThemeId, darkMode);
        paperBase = pal.paperBase;
        paperSecondary = pal.paperSecondary;
        frameBase = pal.frameBase;
        frameBorder = pal.frameBorder;
        inkPrimary = pal.inkPrimary;
        inkSecondary = pal.inkSecondary;
        inkMuted = pal.inkMuted;
        gridLines = pal.gridLines;
        accentBrass = pal.accentBrass;
        accentSecondary = pal.accentSecondary;
        accentAlert = pal.accentAlert;
        accentSuccess = pal.accentSuccess;
        selectionBg = pal.selectionBg;
        syncGtkTheme(pal);
    }

    // Mirror the active palette into GTK 2/3/4 so apps match the shell.
    function syncGtkTheme(pal) {
        if (dryRun)
            return ;

        var payload = {
            "mode": darkMode ? "dark" : "light",
            "themeId": activeThemeId
        };
        for (var i = 0; i < Themes.colorKeys.length; i++) {
            var key = Themes.colorKeys[i];
            payload[key] = "" + pal[key];
        }
        Quickshell.execDetached([localBin + "/carto-set-mode", JSON.stringify(payload)]);
    }

    // ------------------------------------------------------------- matugen --
    function runMatugen() {
        if (dryRun)
            return ;

        var wall = wallpaperPath !== "" ? wallpaperPath : wallpaperDir;
        // Pass the path as a real argv entry — never interpolated into a shell
        // string, so wallpaper names with quotes/spaces/$ cannot execute.
        Quickshell.execDetached(["matugen", "image", wall, "-m", matugenMode, "--json", "hex"]);
        Quickshell.execDetached([localBin + "/carto-apply-matugen"]);
    }

    // -------------------------------------------------------------- config --
    function loadConfig() {
        var cfg = null;
        try {
            var raw = configFile.text();
            if (raw && raw.length > 0)
                cfg = JSON.parse(raw);

        } catch (e) {
            console.warn("[Theme] Could not parse", configPath, "-", e, "- using defaults.");
        }
        applyConfig(cfg);
    }

    function applyConfig(cfg) {
        rawConfig = cfg ? cfg : {
        };
        var geom = rawConfig.geometry || {
        };
        var thm = rawConfig.theming || {
        };
        var hw = rawConfig.hardware || {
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

        if (thm.vignetteEnabled !== undefined)
            vignetteEnabled = thm.vignetteEnabled;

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

        if (thm.fontMono !== undefined && thm.fontMono !== "")
            fontMono = thm.fontMono;

        if (hw.refreshRateNormal !== undefined)
            refreshRateNormal = hw.refreshRateNormal;

        if (hw.refreshRatePowerSave !== undefined)
            refreshRatePowerSave = hw.refreshRatePowerSave;

        var dock = rawConfig.dock || {
        };
        pinnedApps = dock.pinnedApps || [];
        applyPalette();
        syncWorkspaceGap();
        configLoaded = true;
    }

    function queueSaveConfig() {
        if (!configLoaded)
            return ;

        saveConfigTimer.restart();
    }

    function saveConfig() {
        if (!configLoaded || dryRun)
            return ;

        // Merge into the file we loaded so keys this shell does not read
        // (dock.pinnedApps, cursor settings, ...) survive a write.
        var cfg = rawConfig ? rawConfig : {
        };
        if (!cfg.geometry)
            cfg.geometry = {
        };

        if (!cfg.theming)
            cfg.theming = {
        };

        if (!cfg.hardware)
            cfg.hardware = {
        };

        cfg.geometry.frameThickness = frameThickness;
        cfg.geometry.gridColumns = gridColumns;
        cfg.geometry.gridRows = gridRows;
        cfg.geometry.microGridSubdivisions = microSubdivisions;
        cfg.geometry.showGridLines = showGridLines;
        cfg.geometry.gridLineOpacity = gridLineOpacity;
        cfg.theming.activeTheme = activeThemeId;
        cfg.theming.darkMode = darkMode;
        cfg.theming.textureRoughness = textureRoughness;
        cfg.theming.vignetteEnabled = vignetteEnabled;
        cfg.theming.wallpaperPath = wallpaperPath;
        cfg.theming.wallpaperOpacity = wallpaperOpacity;
        cfg.theming.showWorldMap = showWorldMap;
        cfg.theming.matugenEnabled = matugenEnabled;
        cfg.theming.matugenMode = matugenMode;
        cfg.theming.fontMono = fontMono;
        cfg.hardware.refreshRateNormal = refreshRateNormal;
        cfg.hardware.refreshRatePowerSave = refreshRatePowerSave;
        rawConfig = cfg;
        try {
            configFile.setText(JSON.stringify(cfg, null, 2) + "\n");
        } catch (e) {
            console.warn("[Theme] Could not write", configPath, "-", e);
        }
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
    onVignetteEnabledChanged: queueSaveConfig()
    onWallpaperPathChanged: queueSaveConfig()
    onWallpaperOpacityChanged: queueSaveConfig()
    onShowWorldMapChanged: queueSaveConfig()
    onMatugenEnabledChanged: queueSaveConfig()
    onMatugenModeChanged: queueSaveConfig()
    onFontMonoChanged: queueSaveConfig()
    onRefreshRateNormalChanged: queueSaveConfig()
    onRefreshRatePowerSaveChanged: queueSaveConfig()
    Component.onCompleted: loadConfig()

    property FileView configFile: FileView {
        path: themeRoot.configPath
        blockLoading: true
        atomicWrites: true
        printErrors: false
    }

    property Timer saveConfigTimer: Timer {
        interval: 350
        repeat: false
        onTriggered: themeRoot.saveConfig()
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
