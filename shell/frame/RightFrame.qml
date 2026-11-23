import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import ".."
import "."
import "../widgets"

// =============================================================================
// RIGHT FRAME — connectivity, network speed, utilities.
//
// Tick-aligned content lives inside `innerStrip`, which spans exactly the inner
// viewport (screen height minus the frame at top and bottom), so the ruler and
// every control line up with the chart grid.
// =============================================================================
PanelWindow {
    id: rightWindow

    readonly property real cellH: Theme.gridRows > 0 ? (innerStrip.height / Theme.gridRows) : 0
    readonly property real microH: cellH / Math.max(1, Theme.microSubdivisions)

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness
    implicitWidth: Theme.frameThickness
    color: Theme.frameBase

    anchors {
        right: true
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

        // Ruler ticks along the inner (left) boundary of the right frame.
        RulerTicks {
            width: 12
            orientation: "vertical"
            edge: "left"

            anchors {
                top: parent.top
                bottom: parent.bottom
                left: parent.left
            }

        }

        // ================= TOP: CONNECTIVITY ================================
        // Tick-aligned from the top. Each group claims a whole number of
        // micro-grid ticks, so the taller rotated labels stay in register too.
        TickColumn {
            anchorEdge: "top"
            startTick: 1
            pitch: rightWindow.microH
            totalTicks: Theme.gridRows * Math.max(1, Theme.microSubdivisions)

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: parent.bottom
            }

            // Wi-Fi: icon + rotated SSID
            ColumnLayout {
                width: 32
                spacing: 2

                TactileIcon {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    iconSize: 20
                    iconSymbol: "󰤨"
                    isActive: Theme.activeDrawer === "wifi"
                    onClicked: Theme.toggleDrawer("wifi")
                }

                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 68
                    Layout.alignment: Qt.AlignHCenter
                    visible: Theme.systemSsid !== ""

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

            // Bluetooth: icon + rotated device name
            ColumnLayout {
                width: 32
                spacing: 2

                TactileIcon {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 32
                    iconSize: 22
                    iconSymbol: "󰂯"
                    isActive: Theme.activeDrawer === "bluetooth"
                    onClicked: Theme.toggleDrawer("bluetooth")
                }

                Item {
                    Layout.preferredWidth: 32
                    Layout.preferredHeight: 68
                    Layout.alignment: Qt.AlignHCenter
                    visible: Theme.systemBt !== ""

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

            // ================= REAL-TIME NETWORK SPEED =====================
            ColumnLayout {
                width: 32
                spacing: 6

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

        // ================= BOTTOM: UTILITIES ================================
        // Tick-aligned: every seal centres on its own micro-grid tick instead
        // of drifting away from the ruler on a fixed spacing.
        TickColumn {
            anchorEdge: "bottom"
            pitch: rightWindow.microH
            totalTicks: Theme.gridRows * Math.max(1, Theme.microSubdivisions)

            anchors {
                left: parent.left
                right: parent.right
                top: parent.top
                bottom: parent.bottom
            }

            // Displays / projector control. Highlighted whenever an external
            // screen is plugged in, so it is obvious where to go.
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: Displays.externalConnected ? "󰍺" : "󰍹"
                isActive: Theme.activeDrawer === "displays" || Displays.presentationMode
                onClicked: Theme.toggleDrawer("displays")
            }

            // Notification centre
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: Theme.doNotDisturb ? "󰂛" : "󰂚"
                isActive: Theme.activeDrawer === "notifications"
                onClicked: Theme.toggleDrawer("notifications")
                onRightClicked: Theme.doNotDisturb = !Theme.doNotDisturb
            }

            // Clipboard manager
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: "󰅍"
                onClicked: Theme.launchClipboard()
            }

            // Screenshot (region)
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: "󰄀"
                onClicked: Theme.runTool("carto-screenshot", ["region"])
            }

            // Screen recording
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: "󰕧"
                isActive: Theme.screenRecordingActive
                onClicked: Theme.runTool("carto-record", [])
            }

            // Power profile & refresh rate
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: "󰾆"
                isActive: Theme.activeDrawer === "powerprofile"
                onClicked: Theme.toggleDrawer("powerprofile")
            }

            // Night light (hyprsunset)
            TactileIcon {
                width: 26
                height: 26
                implicitHeight: 26
                iconSize: 18
                iconSymbol: Theme.nightLightActive ? "󰛨" : "󰚥"
                isActive: Theme.nightLightActive
                onClicked: Theme.runTool("carto-nightlight-toggle", [])
            }

        }

    }

}
