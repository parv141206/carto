import QtQuick
import Quickshell
import Quickshell.Wayland
import ".."
import "."
import "../settings"

PanelWindow {
    id: hostWindow

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.exclusiveZone: 0

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    color: "transparent"
    visible: Theme.activeDrawer !== ""

    // Backdrop click-catcher to dismiss drawer
    MouseArea {
        anchors.fill: parent
        onClicked: Theme.closeDrawers()
    }

    // Grid Dimensions within the inner workspace
    readonly property real cellW: width / Theme.gridColumns
    readonly property real cellH: height / Theme.gridRows

    // ================= 1. WIFI DRAWER (3 Cols x 5 Rows, Columns 13-16, Rows 0-5) =================
    // Corner expansion from Top-Right
    WifiDrawer {
        id: wifiDrawer
        visible: Theme.activeDrawer === "wifi"
        width: Math.round(3 * hostWindow.cellW)
        height: Math.round(5 * hostWindow.cellH)

        x: hostWindow.width - width
        y: 0

        transformOrigin: Item.TopRight
        scale: visible ? 1.0 : 0.05
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    // ================= 2. BLUETOOTH DRAWER (3 Cols x 4 Rows, Columns 13-16, Rows 1-5) =================
    // Corner expansion from Top-Right
    BluetoothDrawer {
        id: btDrawer
        visible: Theme.activeDrawer === "bluetooth"
        width: Math.round(3 * hostWindow.cellW)
        height: Math.round(4 * hostWindow.cellH)

        x: hostWindow.width - width
        y: Math.round(1 * hostWindow.cellH)

        transformOrigin: Item.TopRight
        scale: visible ? 1.0 : 0.05
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    // ================= 3. POWER PROFILE DRAWER (3 Cols x 3 Rows, Columns 13-16, Rows 4-7) =================
    // Corner expansion from Right/Bottom-Right
    PowerProfileDrawer {
        id: powerProfileDrawer
        visible: Theme.activeDrawer === "powerprofile"
        width: Math.round(3 * hostWindow.cellW)
        height: Math.round(3 * hostWindow.cellH)

        x: hostWindow.width - width
        y: Math.round(4 * hostWindow.cellH)

        transformOrigin: Item.Right
        scale: visible ? 1.0 : 0.05
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    // ================= 4. LAUNCHER DRAWER (5 Cols x 7 Rows, Columns 0-5, Rows 0-7) =================
    // Corner expansion from Top-Left
    LauncherDrawer {
        id: launcherDrawer
        visible: Theme.activeDrawer === "launcher"
        width: Math.round(5 * hostWindow.cellW)
        height: Math.round(7 * hostWindow.cellH)

        x: 0
        y: 0

        transformOrigin: Item.TopLeft
        scale: visible ? 1.0 : 0.05
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    // ================= 5. MEDIA DRAWER (4 Cols x 3 Rows, Columns 6-10, Rows 0-3) =================
    // Expands downward from Top-Center
    MediaDrawer {
        id: mediaDrawer
        visible: Theme.activeDrawer === "media"
        width: Math.round(4 * hostWindow.cellW)
        height: Math.round(3 * hostWindow.cellH)

        x: Math.round(6 * hostWindow.cellW)
        y: 0

        transformOrigin: Item.Top
        scale: visible ? 1.0 : 0.1
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    // ================= 6. NOTIFICATIONS DRAWER (4 Cols x 5 Rows, Columns 6-10, Rows 4-9) =================
    // Expands upward from Bottom-Center
    NotificationsDrawer {
        id: notifsDrawer
        visible: Theme.activeDrawer === "notifications"
        width: Math.round(4 * hostWindow.cellW)
        height: Math.round(5 * hostWindow.cellH)

        x: Math.round(6 * hostWindow.cellW)
        y: hostWindow.height - height

        transformOrigin: Item.Bottom
        scale: visible ? 1.0 : 0.1
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }

    // ================= 7. POWER MODAL (4 Cols x 3 Rows, Columns 6-10, Rows 3-6) =================
    // Expands outward from the exact Center
    PowerModal {
        id: powerModal
        visible: Theme.activeDrawer === "power"
        width: Math.round(4 * hostWindow.cellW)
        height: Math.round(3 * hostWindow.cellH)

        x: Math.round(6 * hostWindow.cellW)
        y: Math.round(3 * hostWindow.cellH)

        transformOrigin: Item.Center
        scale: visible ? 1.0 : 0.0
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // ================= 8. SETTINGS PANEL (FULL MIDDLE WINDOW AREA WITH SIDEBAR) =================
    // Expands smoothly from center
    SettingsModal {
        id: settingsModal
        visible: Theme.activeDrawer === "settings"
        anchors.fill: parent

        transformOrigin: Item.Center
        scale: visible ? 1.0 : 0.92
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
    }

    // ================= 9. THEME QUICK-SELECTOR DRAWER (3.5 Cols x 5.5 Rows, Bottom-Right) =================
    ThemeDrawer {
        id: themeDrawer
        visible: Theme.activeDrawer === "theme"
        width: Math.round(3.5 * hostWindow.cellW)
        height: Math.round(5.5 * hostWindow.cellH)

        x: hostWindow.width - width - Theme.frameThickness
        y: hostWindow.height - height - Theme.frameThickness

        transformOrigin: Item.BottomRight
        scale: visible ? 1.0 : 0.05
        opacity: visible ? 1.0 : 0.0

        Behavior on scale { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
    }
}
