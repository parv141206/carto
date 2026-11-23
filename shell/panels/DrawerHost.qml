import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."
import "."
import "../settings"

// =============================================================================
// DRAWER HOST — grid-following flyout panels.
//
// Every drawer snaps to the a x b macro grid of the INNER workspace, i.e. the
// screen minus the frame on all four sides. Sizes are integer multiples of a
// cell and positions are integer cell offsets from the inner origin, so a
// panel always terminates flush against a grid division line and never splits
// a cell (AGENTS.md section 4). The snapping itself lives in GridDrawer.
// =============================================================================
PanelWindow {
    id: hostWindow

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: 0
    // Take the keyboard only while something is open, so Escape closes drawers
    // and the launcher search field can actually receive typing.
    WlrLayershell.keyboardFocus: Theme.activeDrawer !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    color: "transparent"
    visible: Theme.activeDrawer !== ""
    onVisibleChanged: {
        if (visible)
            keyCatcher.forceActiveFocus();

    }

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    // Backdrop click-catcher to dismiss the open drawer.
    MouseArea {
        anchors.fill: parent
        onClicked: Theme.closeDrawers()
    }

    Item {
        id: keyCatcher

        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Theme.closeDrawers()
    }

    // Wi-Fi: 3 cols x 5 rows, flush to the right margin.
    GridDrawer {
        drawerId: "wifi"
        cols: 3
        rows: 5
        row: 0
        anchorRight: true
        transformOrigin: Item.TopRight

        sourceComponent: WifiDrawer {
        }

    }

    // Bluetooth: 3 cols x 4 rows, right margin, one row down.
    GridDrawer {
        drawerId: "bluetooth"
        cols: 3
        rows: 4
        row: 1
        anchorRight: true
        transformOrigin: Item.TopRight

        sourceComponent: BluetoothDrawer {
        }

    }

    // Displays: 4 cols x 6 rows, right margin. Wider than the other utility
    // drawers because it lists every output with its modes.
    GridDrawer {
        drawerId: "displays"
        cols: 4
        rows: 6
        row: 1
        anchorRight: true
        transformOrigin: Item.TopRight

        sourceComponent: DisplayDrawer {
        }

    }

    // Power profiles: 3 cols x 3 rows, right margin, lower half.
    GridDrawer {
        drawerId: "powerprofile"
        cols: 3
        rows: 3
        row: 4
        anchorRight: true
        transformOrigin: Item.Right

        sourceComponent: PowerProfileDrawer {
        }

    }

    // Launcher: 5 cols x 7 rows, flush to the left margin.
    GridDrawer {
        drawerId: "launcher"
        cols: 5
        rows: 7
        col: 0
        row: 0
        transformOrigin: Item.TopLeft

        sourceComponent: LauncherDrawer {
        }

    }

    // Media detail: 4 cols x 3 rows, anchored below the top bar.
    GridDrawer {
        drawerId: "media"
        cols: 4
        rows: 3
        col: 6
        row: 0
        collapsedScale: 0.1
        transformOrigin: Item.Top

        sourceComponent: MediaDrawer {
        }

    }

    // Notification centre: 4 cols x 5 rows, anchored above the bottom bar.
    GridDrawer {
        drawerId: "notifications"
        cols: 4
        rows: 5
        col: 6
        anchorBottom: true
        collapsedScale: 0.1
        transformOrigin: Item.Bottom

        sourceComponent: NotificationsDrawer {
        }

    }

    // Power menu: 4 cols x 3 rows, centred on the chart.
    GridDrawer {
        drawerId: "power"
        cols: 4
        rows: 3
        col: Math.round((Theme.gridColumns - 4) / 2)
        row: Math.round((Theme.gridRows - 3) / 2)
        collapsedScale: 0
        openDuration: 240
        transformOrigin: Item.Center

        sourceComponent: PowerModal {
        }

    }

    // Theme quick-selector: 4 cols x 6 rows, bottom-right corner.
    GridDrawer {
        drawerId: "theme"
        cols: 4
        rows: 6
        anchorRight: true
        anchorBottom: true
        transformOrigin: Item.BottomRight

        sourceComponent: ThemeDrawer {
        }

    }

    // Master settings: the whole inner drafting viewport.
    GridDrawer {
        drawerId: "settings"
        fillViewport: true
        collapsedScale: 0.92
        openDuration: 240
        transformOrigin: Item.Center

        sourceComponent: SettingsModal {
        }

    }

}
