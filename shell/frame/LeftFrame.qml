import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import ".."
import "."
import "../widgets"

PanelWindow {
    id: leftWindow

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness

    anchors {
        left: true
        top: true
        bottom: true
    }

    implicitWidth: Theme.frameThickness
    color: Theme.frameBase

    // Minimal fine paper texture overlay
    Image {
        anchors.fill: parent
        source: Theme.texturePath
        fillMode: Image.Tile
        opacity: Theme.darkMode ? 0.50 : 0.45
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        border.color: Theme.frameBorder
        border.width: 1
    }

    // Ruler calibration ticks along the right boundary
    RulerTicks {
        anchors {
            top: parent.top
            bottom: parent.bottom
            right: parent.right
        }
        width: 12
        orientation: "vertical"
        edge: "right"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ================= WORKSPACES LIST (EXACT RULER TICK ALIGNED, 1-9) =================
        Item {
            Layout.preferredWidth: parent.width
            Layout.preferredHeight: Math.round(9.5 * (Theme.cellHeight / Theme.microSubdivisions))
            Layout.alignment: Qt.AlignHCenter

            Repeater {
                model: [1, 2, 3, 4, 5, 6, 7, 8, 9]
                delegate: Rectangle {
                    required property int modelData
                    required property int index

                    width: 24
                    height: 24
                    radius: 12
                    anchors.horizontalCenter: parent.horizontalCenter
                    // Center mathematically aligned with RulerTicks micro-division
                    y: Math.round(modelData * (Theme.cellHeight / Theme.microSubdivisions)) - 12

                    readonly property bool isCurrent: (Hyprland.focusedWorkspace ? (Hyprland.focusedWorkspace.id === modelData) : (modelData === 1))

                    color: isCurrent ? Theme.accentBrass : (wsMouse.containsMouse ? Theme.selectionBg : "transparent")
                    border.color: isCurrent ? Theme.frameBorder : (wsMouse.containsMouse ? Theme.frameBorder : Theme.inkMuted)
                    border.width: isCurrent ? 1.5 : 1

                    Behavior on color { ColorAnimation { duration: 120 } }

                    Text {
                        anchors.centerIn: parent
                        text: modelData.toString()
                        color: parent.isCurrent ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                        font.family: Theme.fontDisplay
                        font.pixelSize: 11
                        font.bold: true
                    }

                    MouseArea {
                        id: wsMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Hyprland.dispatch("workspace " + modelData);
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true } // Spacer

        // ================= ACTIVE WINDOW TITLE (VERTICAL BADGE) =================
        Item {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: 180
            Layout.alignment: Qt.AlignHCenter

            Text {
                id: windowTitleLabel
                anchors.centerIn: parent
                width: 170
                rotation: -90
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
                text: (Hyprland.activeToplevel && Hyprland.activeToplevel.title && Hyprland.activeToplevel.title !== "")
                      ? Hyprland.activeToplevel.title
                      : "Desktop"
                color: Theme.inkSecondary
                font.family: Theme.fontDisplay
                font.pixelSize: 11
                font.italic: true
            }
        }

        Item { Layout.fillHeight: true } // Spacer

        // ================= BOTTOM-LEFT: WINDOW CONTROLS & UTILITIES =================
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: Math.round((Theme.cellHeight / Theme.microSubdivisions) - 13)
            spacing: 8

            // 1. Dwindle Window Layout Split Toggle
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 16
                iconSymbol: "󰕰"
                onClicked: Hyprland.dispatch("layoutmsg togglesplit")
            }

            // 2. Floating Window Mode Toggle
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 16
                iconSymbol: "󱂬"
                onClicked: Hyprland.dispatch("togglefloating")
            }

            // 3. Monocle / Fullscreen Toggle
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 16
                iconSymbol: "󰊓"
                onClicked: Hyprland.dispatch("fullscreen")
            }

            // 4. Quick Terminal Launcher (Kitty)
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 16
                iconSymbol: "󰞷"
                onClicked: Quickshell.execDetached(["kitty"])
            }
        }
    }
}
