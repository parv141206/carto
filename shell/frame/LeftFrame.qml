import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import ".."
import "."
import "../widgets"

// =============================================================================
// LEFT FRAME — workspaces, active window title, window controls.
//
// Everything that must line up with the chart grid lives inside `innerStrip`,
// which spans exactly the inner viewport (screen height minus the frame at top
// and bottom). Positioning relative to the full window height would offset
// every tick and workspace dot by one frame thickness.
// =============================================================================
PanelWindow {
    id: leftWindow

    readonly property real cellH: Theme.gridRows > 0 ? (innerStrip.height / Theme.gridRows) : 0
    readonly property real microH: cellH / Math.max(1, Theme.microSubdivisions)

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness
    implicitWidth: Theme.frameThickness
    color: Theme.frameBase

    anchors {
        left: true
        top: true
        bottom: true
    }

    Image {
        anchors.fill: parent
        source: Theme.texturePath
        fillMode: Image.Tile
        opacity: Theme.darkMode ? 0.5 : 0.45
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: Theme.frameBorder
        border.width: 1
    }

    // The inner viewport strip: the only coordinate space that matches the grid.
    Item {
        id: innerStrip

        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
            right: parent.right
            topMargin: Theme.frameThickness
            bottomMargin: Theme.frameThickness
        }

        // Ruler ticks along the inner (right) boundary of the left frame.
        RulerTicks {
            width: 12
            orientation: "vertical"
            edge: "right"

            anchors {
                top: parent.top
                bottom: parent.bottom
                right: parent.right
            }

        }

        // ================= WORKSPACES (ALIGNED TO MICRO-GRID TICKS) ========
        Repeater {
            model: Theme.gridRows

            delegate: Rectangle {
                required property int index

                readonly property int workspaceId: index + 1
                readonly property bool isCurrent: Hyprland.focusedWorkspace ? (Hyprland.focusedWorkspace.id === workspaceId) : (workspaceId === 1)

                width: 24
                height: 24
                radius: 12
                anchors.horizontalCenter: parent.horizontalCenter
                // Centred on the n-th micro-grid tick.
                y: Math.round(workspaceId * leftWindow.microH) - (height / 2)
                color: isCurrent ? Theme.accentBrass : (wsMouse.containsMouse ? Theme.selectionBg : "transparent")
                border.color: isCurrent ? Theme.frameBorder : (wsMouse.containsMouse ? Theme.frameBorder : Theme.inkMuted)
                border.width: isCurrent ? 1.5 : 1

                Text {
                    anchors.centerIn: parent
                    text: parent.workspaceId
                    color: parent.isCurrent ? Theme.onAccent : Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 11
                    font.bold: true
                }

                MouseArea {
                    id: wsMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Hyprland.dispatch("workspace " + parent.workspaceId)
                }

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }

                }

            }

        }

        // ================= ACTIVE WINDOW TITLE (VERTICAL BADGE) ============
        Item {
            anchors.centerIn: parent
            width: Theme.frameThickness
            height: 180

            Text {
                anchors.centerIn: parent
                width: 170
                rotation: -90
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                text: (Hyprland.activeToplevel && Hyprland.activeToplevel.title && Hyprland.activeToplevel.title !== "") ? Hyprland.activeToplevel.title : "Desktop"
                color: Theme.inkSecondary
                font.family: Theme.fontDisplay
                font.pixelSize: 11
                font.italic: true
            }

        }

        // ================= WINDOW CONTROLS & UTILITIES =====================
        // Tick-aligned, like the workspace seals above: each control centres on
        // its own micro-grid tick rather than drifting on a fixed spacing.
        TickColumn {
            anchorEdge: "bottom"
            pitch: leftWindow.microH
            totalTicks: Theme.gridRows * Math.max(1, Theme.microSubdivisions)

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: parent.bottom
            }

            // Dwindle split toggle
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 16
                iconSymbol: "󰕰"
                onClicked: Hyprland.dispatch("layoutmsg togglesplit")
            }

            // Floating window toggle
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 16
                iconSymbol: "󱂬"
                onClicked: Hyprland.dispatch("togglefloating")
            }

            // Monocle / fullscreen toggle
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 16
                iconSymbol: "󰊓"
                onClicked: Hyprland.dispatch("fullscreen")
            }

            // Quick terminal — first entry of dock.pinnedApps, else a fallback.
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 16
                iconSymbol: "󰞷"
                onClicked: Theme.launchTerminal()
            }

        }

    }

}
