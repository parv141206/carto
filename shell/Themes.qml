pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// =============================================================================
// THEME CATALOG — single source of truth.
//
// Palettes live in config/themes/*.json and are listed in config/themes/index.json.
// Nothing else in the shell is allowed to hardcode a palette: Theme.qml, the
// ThemeDrawer swatches and the Settings palette grid all read from here.
// =============================================================================
QtObject {
    id: catalogRoot

    // Every color key a palette must define.
    readonly property var colorKeys: ["paperBase", "paperSecondary", "frameBase", "frameBorder", "inkPrimary", "inkSecondary", "inkMuted", "gridLines", "accentBrass", "accentSecondary", "accentAlert", "accentSuccess", "selectionBg"]

    readonly property string themeDir: Quickshell.shellDir + "/../config/themes"

    // id -> { id, name, description, light: {...}, dark: {...} }
    property var catalog: ({})
    // Ordered list of theme ids, as given by index.json.
    property var order: []
    // Ordered list of full theme objects — bind list views to this.
    property var list: []
    property bool loaded: false

    // Last-resort palette so the shell still renders if config/themes is missing.
    readonly property var fallbackPalette: ({
        "paperBase": "#191613",
        "paperSecondary": "#231F1A",
        "frameBase": "#201B16",
        "frameBorder": "#736452",
        "inkPrimary": "#E2D7C3",
        "inkSecondary": "#A99C88",
        "inkMuted": "#756A59",
        "gridLines": "#E2D7C3",
        "accentBrass": "#D8A243",
        "accentSecondary": "#44708E",
        "accentAlert": "#C44546",
        "accentSuccess": "#5C9963",
        "selectionBg": "#362F27"
    })

    readonly property Component fileComponent: Component {
        FileView {
            blockLoading: true
            printErrors: false
        }
    }

    // Blocking read of a single file. Returns parsed JSON, or null.
    function readJson(path) {
        var view = fileComponent.createObject(catalogRoot, {
            "path": path
        });
        if (!view)
            return null;

        var parsed = null;
        try {
            var raw = view.text();
            if (raw && raw.length > 0)
                parsed = JSON.parse(raw);
        } catch (e) {
            console.warn("[Themes] Could not read", path, "-", e);
        }
        view.destroy();
        return parsed;
    }

    function load() {
        var ids = readJson(themeDir + "/index.json");
        if (!ids || ids.length === 0) {
            console.warn("[Themes] index.json missing or empty at", themeDir);
            loaded = true;
            return ;
        }
        var built = {};
        var builtOrder = [];
        var builtList = [];
        for (var i = 0; i < ids.length; i++) {
            var id = ids[i];
            var theme = readJson(themeDir + "/" + id + ".json");
            if (!theme) {
                console.warn("[Themes] Skipping missing theme:", id);
                continue;
            }
            if (!theme.light || !theme.dark) {
                console.warn("[Themes] Theme", id, "is missing a light or dark variant — skipped.");
                continue;
            }
            // Every theme must define both modes in full (AGENTS.md §5).
            var incomplete = [];
            for (var k = 0; k < colorKeys.length; k++) {
                var key = colorKeys[k];
                if (theme.light[key] === undefined || theme.dark[key] === undefined)
                    incomplete.push(key);

            }
            if (incomplete.length > 0)
                console.warn("[Themes] Theme", id, "is missing keys:", incomplete.join(", "));

            theme.id = theme.id || id;
            built[theme.id] = theme;
            builtOrder.push(theme.id);
            builtList.push(theme);
        }
        catalog = built;
        order = builtOrder;
        list = builtList;
        loaded = true;
    }

    function has(id) {
        return catalog[id] !== undefined;
    }

    // Palette object for a theme id in the requested mode.
    function palette(id, dark) {
        var theme = catalog[id];
        if (!theme)
            return fallbackPalette;

        var pal = dark ? theme.dark : theme.light;
        return pal ? pal : fallbackPalette;
    }

    function displayName(id) {
        var theme = catalog[id];
        return theme && theme.name ? theme.name : id;
    }

    function description(id) {
        var theme = catalog[id];
        return theme && theme.description ? theme.description : "";
    }

    // Five representative colors for a preview swatch row.
    function swatch(id, dark) {
        var pal = palette(id, dark);
        return [pal.paperBase, pal.frameBase, pal.inkPrimary, pal.accentBrass, pal.accentSecondary];
    }

    Component.onCompleted: load()
}
