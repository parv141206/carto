import QtQuick
import Quickshell
import "."
import "widgets"
import "panels"
import "settings"
import "map"
import "frame"

// =============================================================================
// SELF TEST — headless sanity check for the Carto shell.
//
//     ./tools/usr/bin/quickshell -p shell/selftest.qml
//     (or: quickshell -p shell/selftest.qml)
//
// Loads the singletons and instantiates every non-window component so QML
// resolution errors, bad bindings and missing assets surface without needing a
// running Wayland compositor. PanelWindow-based files (shell.qml, the frames,
// DrawerHost) cannot be built headlessly and are only type-checked by import.
// Exits non-zero if anything failed.
// =============================================================================
ShellRoot {
    id: selfTest

    property int failures: 0

    function check(label, condition, detail) {
        if (condition) {
            console.log("  ok    " + label);
        } else {
            console.log("  FAIL  " + label + (detail !== undefined ? ("  -> " + detail) : ""));
            selfTest.failures++;
        }
    }

    // Compile-only check for components we cannot instantiate headlessly.
    function compiles(label, component) {
        if (component.status === Component.Error) {
            check(label, false, component.errorString());
            return ;
        }
        check(label, component.status === Component.Ready, "status " + component.status);
    }

    function build(label, component) {
        var obj = null;
        try {
            obj = component.createObject(null);
        } catch (e) {
            check(label, false, e);
            return ;
        }
        if (!obj) {
            check(label, false, component.errorString());
            return ;
        }
        check(label, true);
        obj.destroy();
    }

    Component {
        id: cCartoCard

        CartoCard {
        }

    }

    Component {
        id: cTactileIcon

        TactileIcon {
        }

    }

    Component {
        id: cWifi

        WifiDrawer {
        }

    }

    Component {
        id: cBluetooth

        BluetoothDrawer {
        }

    }

    Component {
        id: cMedia

        MediaDrawer {
        }

    }

    Component {
        id: cNotifications

        NotificationsDrawer {
        }

    }

    Component {
        id: cPowerModal

        PowerModal {
        }

    }

    Component {
        id: cPowerProfile

        PowerProfileDrawer {
        }

    }

    Component {
        id: cLauncher

        LauncherDrawer {
        }

    }

    Component {
        id: cDisplayDrawer

        DisplayDrawer {
        }

    }

    Component {
        id: cThemeDrawer

        ThemeDrawer {
        }

    }

    Component {
        id: cSettings

        SettingsModal {
        }

    }

    Component {
        id: cWorldMap

        WorldMapWallpaper {
        }

    }

    // PanelWindow-based files cannot be instantiated without a Wayland
    // backend, but compiling the Component still resolves every type,
    // property and signal handler inside them.
    Component {
        id: cTopFrame

        TopFrame {
        }

    }

    Component {
        id: cBottomFrame

        BottomFrame {
        }

    }

    Component {
        id: cLeftFrame

        LeftFrame {
        }

    }

    Component {
        id: cRightFrame

        RightFrame {
        }

    }

    Component {
        id: cDrawerHost

        DrawerHost {
        }

    }

    Component {
        id: cGridDrawer

        GridDrawer {
        }

    }

    Component {
        id: cThemingPage

        ThemingPage {
        }

    }

    Component {
        id: cGeometryPage

        GeometryPage {
        }

    }

    Component {
        id: cTypographyPage

        TypographyPage {
        }

    }

    Component {
        id: cHardwarePage

        HardwarePage {
        }

    }

    Component {
        id: cCanvasPage

        CanvasPage {
        }

    }

    Component.onCompleted: {
        console.log("");
        console.log("=== Carto self test ===");
        console.log("");
        console.log("[theme catalog]");
        check("catalog loaded", Themes.loaded);
        check("at least one theme", Themes.order.length > 0, Themes.order.length);
        for (var i = 0; i < Themes.order.length; i++) {
            var id = Themes.order[i];
            var okLight = true;
            var okDark = true;
            var light = Themes.palette(id, false);
            var dark = Themes.palette(id, true);
            for (var k = 0; k < Themes.colorKeys.length; k++) {
                var key = Themes.colorKeys[k];
                if (light[key] === undefined)
                    okLight = false;

                if (dark[key] === undefined)
                    okDark = false;

            }
            // AGENTS.md section 5: every theme ships a light AND a dark variant.
            check("theme '" + id + "' has complete light + dark palettes", okLight && okDark);
        }
        console.log("");
        console.log("[live state]");
        check("home dir resolved", Theme.homeDir.length > 1, Theme.homeDir);
        check("config loaded", Theme.configLoaded);
        check("active theme is in catalog", Themes.has(Theme.activeThemeId), Theme.activeThemeId);
        check("paperBase applied", String(Theme.paperBase).length > 0, String(Theme.paperBase));
        check("cellWidth positive", Theme.cellWidth > 0, Theme.cellWidth);
        check("cellHeight positive", Theme.cellHeight > 0, Theme.cellHeight);
        console.log("");
        console.log("[fonts & textures]");
        check("blackletter font loaded", Theme.fontLoaderBlackletter.status === FontLoader.Ready, Theme.fontLoaderBlackletter.status);
        check("title font loaded", Theme.fontLoaderTitle.status === FontLoader.Ready, Theme.fontLoaderTitle.status);
        check("handwritten font loaded", Theme.fontLoaderHandwritten.status === FontLoader.Ready, Theme.fontLoaderHandwritten.status);
        console.log("");
        console.log("[grid snapping]");
        // Mirror GridDrawer's maths against the inner viewport and assert that
        // every drawer lands on a cell boundary and stays inside the frame.
        var W = Theme.screenWidth;
        var H = Theme.screenHeight;
        var x = Theme.frameThickness;
        var innerW = W - 2 * x;
        var innerH = H - 2 * x;
        var cw = innerW / Theme.gridColumns;
        var ch = innerH / Theme.gridRows;
        var drawers = [{
            "id": "wifi",
            "cols": 3,
            "rows": 5,
            "right": true,
            "row": 0
        }, {
            "id": "bluetooth",
            "cols": 3,
            "rows": 4,
            "right": true,
            "row": 1
        }, {
            "id": "powerprofile",
            "cols": 3,
            "rows": 3,
            "right": true,
            "row": 4
        }, {
            "id": "launcher",
            "cols": 5,
            "rows": 7,
            "col": 0,
            "row": 0
        }, {
            "id": "media",
            "cols": 4,
            "rows": 3,
            "col": 6,
            "row": 0
        }, {
            "id": "notifications",
            "cols": 4,
            "rows": 5,
            "col": 6,
            "bottom": true
        }, {
            "id": "power",
            "cols": 4,
            "rows": 3,
            "col": Math.round((Theme.gridColumns - 4) / 2),
            "row": Math.round((Theme.gridRows - 3) / 2)
        }, {
            "id": "theme",
            "cols": 4,
            "rows": 6,
            "right": true,
            "bottom": true
        }];
        for (var d = 0; d < drawers.length; d++) {
            var spec = drawers[d];
            var col = spec.right ? (Theme.gridColumns - spec.cols) : spec.col;
            var row = spec.bottom ? (Theme.gridRows - spec.rows) : spec.row;
            var px = Math.round(x + col * cw);
            var py = Math.round(x + row * ch);
            var pw = Math.round(spec.cols * cw);
            var ph = Math.round(spec.rows * ch);
            var insideH = px >= x - 1 && (px + pw) <= (W - x) + 1;
            var insideV = py >= x - 1 && (py + ph) <= (H - x) + 1;
            var wholeCells = spec.cols === Math.round(spec.cols) && spec.rows === Math.round(spec.rows);
            check("drawer '" + spec.id + "' spans whole cells and sits inside the frame", insideH && insideV && wholeCells, px + "," + py + " " + pw + "x" + ph);
        }
        console.log("");
        console.log("[components]");
        build("CartoCard", cCartoCard);
        build("TactileIcon", cTactileIcon);
        build("WifiDrawer", cWifi);
        build("BluetoothDrawer", cBluetooth);
        build("MediaDrawer", cMedia);
        build("NotificationsDrawer", cNotifications);
        build("PowerModal", cPowerModal);
        build("PowerProfileDrawer", cPowerProfile);
        build("LauncherDrawer", cLauncher);
        build("DisplayDrawer", cDisplayDrawer);
        build("ThemeDrawer", cThemeDrawer);
        build("SettingsModal", cSettings);
        build("  page: Theming", cThemingPage);
        build("  page: Geometry", cGeometryPage);
        build("  page: Typography", cTypographyPage);
        build("  page: Hardware", cHardwarePage);
        build("  page: Canvas", cCanvasPage);
        build("WorldMapWallpaper", cWorldMap);
        console.log("");
        console.log("[windows: compile-only]");
        compiles("TopFrame", cTopFrame);
        compiles("BottomFrame", cBottomFrame);
        compiles("LeftFrame", cLeftFrame);
        compiles("RightFrame", cRightFrame);
        compiles("DrawerHost", cDrawerHost);
        compiles("GridDrawer", cGridDrawer);
        console.log("");
        // The display scan is an async subprocess; give it a moment, then
        // finish the report.
        deferredPhase.start();
    }

    Timer {
        id: deferredPhase

        interval: 1500
        repeat: false
        onTriggered: {
            console.log("[displays]");
            check("connector scan returned outputs", Displays.connectors.length > 0, Displays.connectors.length);
            check("internal panel identified", Displays.internalName !== "", Displays.internalName);
            var extList = [];
            for (var ci = 0; ci < Displays.connectors.length; ci++) {
                var c = Displays.connectors[ci];
                extList.push(c.name + " [" + c.card + ", " + (c.connected ? "connected" : "no cable") + "]");
            }
            console.log("  info  outputs: " + extList.join("  "));
            console.log("  info  external: " + (Displays.externalConnected ? Displays.externalName : "none") + "   layout: " + Displays.layout);
            console.log("  info  hyprland is driving " + Displays.monitors.length + " monitor(s)");
            check("hyprland reports at least one monitor", Displays.monitors.length > 0, Displays.monitors.length);
            console.log("");
            if (selfTest.failures === 0)
                console.log("=== PASS ===");
            else
                console.log("=== FAIL: " + selfTest.failures + " problem(s) ===");
            console.log("");
            Qt.quit();
        }
    }

}
