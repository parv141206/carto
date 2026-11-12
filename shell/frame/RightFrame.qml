import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "."
import "../widgets"

PanelWindow {
    id: rightWindow

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness

    anchors {
        right: true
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

    // Ruler calibration ticks along the left boundary
    RulerTicks {
        anchors {
            top: parent.top
            bottom: parent.bottom
            left: parent.left
        }
        width: 12
        orientation: "vertical"
        edge: "left"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // ================= TOP: CONNECTIVITY (RULER TICK ALIGNED) =================
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: Math.round((Theme.cellHeight / Theme.microSubdivisions) - 13)
            spacing: 6

            // WiFi Group (Icon + Rotated SSID)
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 2

                TactileIcon {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    iconSize: 20
                    iconSymbol: "󰤨"
                    isActive: Theme.activeDrawer === "wifi"
                    onClicked: Theme.toggleDrawer("wifi")
                }

                // Rotated WiFi SSID Name
                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 68
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        width: 64
                        rotation: 90
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        text: Theme.systemSsid
                        color: Theme.activeDrawer === "wifi" ? Theme.accentBrass : Theme.inkSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.toggleDrawer("wifi")
                    }
                }
            }

            // Bluetooth Group (Icon + Rotated Device Name)
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                spacing: 2

                TactileIcon {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    iconSize: 22
                    iconSymbol: "󰂯"
                    isActive: Theme.activeDrawer === "bluetooth"
                    onClicked: Theme.toggleDrawer("bluetooth")
                }

                // Rotated Bluetooth Name
                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 68
                    Layout.alignment: Qt.AlignHCenter

                    Text {
                        anchors.centerIn: parent
                        width: 64
                        rotation: 90
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        text: Theme.systemBt
                        color: Theme.activeDrawer === "bluetooth" ? Theme.accentBrass : Theme.inkSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.toggleDrawer("bluetooth")
                    }
                }
            }

            // ================= REAL-TIME NETWORK SPEED (ROTATED 90°) =================
            ColumnLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.topMargin: 4
                spacing: 6

                // Download (Rotated 90°)
                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 46
                    Layout.alignment: Qt.AlignHCenter

                    RowLayout {
                        anchors.centerIn: parent
                        rotation: 90
                        spacing: 4

                        Text {
                            text: "󰇚"
                            color: Theme.accentBrass
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }
                        Text {
                            text: Theme.systemNetDown
                            color: Theme.inkPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                }

                // Upload (Rotated 90°)
                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 46
                    Layout.alignment: Qt.AlignHCenter

                    RowLayout {
                        anchors.centerIn: parent
                        rotation: 90
                        spacing: 4

                        Text {
                            text: "󰕒"
                            color: Theme.inkSecondary
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }
                        Text {
                            text: Theme.systemNetUp
                            color: Theme.inkPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                }
            }
        }

        Item { Layout.fillHeight: true } // Spacer

        // ================= BOTTOM: UTILITIES (EXACT RULER TICK ALIGNED) =================
        ColumnLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.bottomMargin: Math.round((Theme.cellHeight / Theme.microSubdivisions) - 13)
            spacing: Math.max(1, Math.round((Theme.cellHeight / Theme.microSubdivisions) - 26))

            // Clipboard Manager
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 18
                iconSymbol: "󰅍"
                onClicked: Quickshell.execDetached(["bash", "-c", "cliphist list | rofi -dmenu -p '󰅍 Clipboard' -theme ~/.config/rofi/carto.rasi | cliphist decode | wl-copy"])
            }

            // Screenshot (Region)
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 18
                iconSymbol: "󰄀"
                onClicked: Quickshell.execDetached(["/home/parv/.local/bin/carto-screenshot", "region"])
            }

            // Screen Recording (Pulses or Highlights when Active)
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 18
                iconSymbol: "󰕧"
                isActive: Theme.screenRecordingActive
                onClicked: Quickshell.execDetached(["/home/parv/.local/bin/carto-record"])
            }

            // Power Profile & Refresh Rate Panel
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 18
                iconSymbol: "󰾆"
                isActive: Theme.activeDrawer === "powerprofile"
                onClicked: Theme.toggleDrawer("powerprofile")
            }

            // Night Light / Warm Drafting Filter Toggle (hyprsunset 3800K)
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 18
                iconSymbol: Theme.nightLightActive ? "󰛨" : "󰚥"
                isActive: Theme.nightLightActive
                onClicked: Quickshell.execDetached(["/home/parv/.local/bin/carto-nightlight-toggle"])
            }

            // Do Not Disturb (DND)
            TactileIcon {
                Layout.preferredWidth: 26
                Layout.preferredHeight: 26
                iconSize: 18
                iconSymbol: "󰂛"
                onClicked: {
                    console.log("Toggle DND");
                }
            }
        }
    }
}
