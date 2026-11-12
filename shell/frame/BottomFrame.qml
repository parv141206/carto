import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import ".."
import "."
import "../widgets"

PanelWindow {
    id: bottomWindow

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness

    anchors {
        bottom: true
        left: true
        right: true
    }

    implicitHeight: Theme.frameThickness
    color: Theme.frameBase

    // Active MPRIS Player & Playback Progress
    readonly property var activePlayer: (Mpris.players.values.length > 0) ? Mpris.players.values[0] : null
    property real trackPosition: (activePlayer && activePlayer.position) ? activePlayer.position : 0.0
    property real trackLength: (activePlayer && activePlayer.length) ? activePlayer.length : 0.0
    readonly property real trackProgress: (trackLength > 0) ? Math.max(0.0, Math.min(1.0, trackPosition / trackLength)) : 0.0

    Timer {
        interval: 250
        running: activePlayer !== null && activePlayer.playbackState === MprisPlaybackState.Playing
        repeat: true
        onTriggered: {
            if (activePlayer) {
                bottomWindow.trackPosition = activePlayer.position;
                bottomWindow.trackLength = activePlayer.length;
            }
        }
    }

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

    // Ruler calibration ticks along the top boundary
    RulerTicks {
        id: bottomRuler
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: Theme.frameThickness
            rightMargin: Theme.frameThickness
        }
        height: 12
        orientation: "horizontal"
        edge: "top"
    }

    // ================= MPRIS BOTTOM RULER TRACK SCRUBBER =================
    // Hairline track elapsed bar along the top edge of bottom frame
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: Theme.frameThickness
        width: Math.max(0, Theme.innerWidth * bottomWindow.trackProgress)
        height: 2
        color: Theme.accentBrass
        visible: bottomWindow.trackLength > 0
        z: 10
    }

    // Brass Vernier Needle Cursor (▲)
    Item {
        id: scrubberCursor
        anchors.top: parent.top
        anchors.topMargin: -1
        x: Theme.frameThickness + (Theme.innerWidth * bottomWindow.trackProgress) - (width / 2)
        width: 12
        height: 12
        visible: bottomWindow.trackLength > 0
        z: 12

        Text {
            anchors.centerIn: parent
            text: "▲"
            color: Theme.accentBrass
            font.pixelSize: 9
        }
    }

    // Interactive Scrubber MouseArea over the entire bottom ruler width
    MouseArea {
        id: rulerScrubberArea
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.frameThickness
        anchors.rightMargin: Theme.frameThickness
        height: 14
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        z: 15

        function seekTo(mouse) {
            if (bottomWindow.activePlayer && bottomWindow.trackLength > 0) {
                var pct = Math.max(0.0, Math.min(1.0, mouse.x / width));
                bottomWindow.activePlayer.position = pct * bottomWindow.trackLength;
                bottomWindow.trackPosition = pct * bottomWindow.trackLength;
            }
        }

        onPressed: function(mouse) { seekTo(mouse); }
        onPositionChanged: function(mouse) { if (pressed) seekTo(mouse); }
    }

    // ================= LITERAL CENTER: MPRIS SONG CONTROLS & TRACK TITLE (X = SCREEN_WIDTH / 2) =================
    RowLayout {
        anchors.centerIn: parent
        z: 20
        spacing: 12

        // Prev button
        Text {
            text: "󰒮"
            color: Theme.inkPrimary
            font.family: Theme.fontMono
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (Mpris.players.values.length > 0) Mpris.players.values[0].previous();
            }
        }

        // Centered Play / Pause Button
        Rectangle {
            id: playButtonRoot
            width: 24
            height: 24
            radius: 12
            color: playMouse.pressed ? Theme.selectionBg : (playMouse.containsMouse ? Theme.selectionBg : "transparent")
            border.color: Theme.frameBorder
            border.width: 1

            readonly property bool isPlaying: (Mpris.players.values.length > 0 && Mpris.players.values[0].playbackState === MprisPlaybackState.Playing)

            Canvas {
                id: playCanvas
                anchors.fill: parent

                property bool playing: playButtonRoot.isPlaying
                onPlayingChanged: playCanvas.requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = Theme.inkPrimary;

                    var cx = width / 2;
                    var cy = height / 2;

                    if (playButtonRoot.isPlaying) {
                        // Draw Pause bars
                        ctx.fillRect(cx - 5, cy - 5, 3, 10);
                        ctx.fillRect(cx + 2, cy - 5, 3, 10);
                    } else {
                        // Draw Mathematically Centered Equilateral Play Triangle
                        ctx.beginPath();
                        ctx.moveTo(cx - 3.5, cy - 5.5);
                        ctx.lineTo(cx + 5.5, cy);
                        ctx.lineTo(cx - 3.5, cy + 5.5);
                        ctx.closePath();
                        ctx.fill();
                    }
                }
            }

            MouseArea {
                id: playMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: if (Mpris.players.values.length > 0) Mpris.players.values[0].togglePlaying();
            }
        }

        // Next button
        Text {
            text: "󰒭"
            color: Theme.inkPrimary
            font.family: Theme.fontMono
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: if (Mpris.players.values.length > 0) Mpris.players.values[0].next();
            }
        }

        // Track Title (Indie Flower Handwritten Vibe)
        Text {
            Layout.maximumWidth: 320
            elide: Text.ElideRight
            text: (Mpris.players.values.length > 0 && Mpris.players.values[0].trackTitle !== "")
                  ? (Mpris.players.values[0].trackTitle + " — " + Mpris.players.values[0].trackArtist)
                  : "No media playing"
            color: Theme.inkSecondary
            font.family: Theme.fontHandwritten
            font.pixelSize: 14

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Theme.toggleDrawer("media")
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ================= BOTTOM-LEFT CORNERSTONE: MASTER SETTINGS =================
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 22
            iconSymbol: "󰒓"
            isActive: Theme.activeDrawer === "settings"
            onClicked: Theme.toggleDrawer("settings")
        }

        // ================= BAROMETER, WEATHER & LOCAL IP SEAL =================
        RowLayout {
            Layout.leftMargin: 12
            spacing: 8
            Layout.alignment: Qt.AlignVCenter

            RowLayout {
                spacing: 5
                Text {
                    text: "󰖐"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 14
                }

                Text {
                    text: Theme.systemWeather
                    color: Theme.inkSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 12
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Local Station IP
            RowLayout {
                spacing: 4
                Text {
                    text: "󰩟"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }
                Text {
                    text: Theme.systemLocalIp
                    color: Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 12
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Linux Kernel Release Badge
            RowLayout {
                spacing: 4
                Text {
                    text: "󰌽"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }
                Text {
                    text: Theme.systemKernel
                    color: Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
            }
        }

        // ================= CENTER SPACER =================
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        // ================= UPTIME, DISPLAY & NAVIGATIONAL TELEMETRY =================
        RowLayout {
            Layout.rightMargin: 12
            spacing: 8
            Layout.alignment: Qt.AlignVCenter

            // System Uptime
            RowLayout {
                spacing: 4
                Text {
                    text: "󱑎"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }
                Text {
                    text: "UP " + Theme.systemUptime
                    color: Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 12
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Display Mode & Refresh Rate
            RowLayout {
                spacing: 4
                Text {
                    text: "󰍹"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }
                Text {
                    text: "1920×1080 @ " + Theme.systemRefreshRate
                    color: Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 12
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Coordinates Watermark
            RowLayout {
                spacing: 5
                Text {
                    text: "󰘳"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }

                Text {
                    text: Theme.systemCoords !== "" ? Theme.systemCoords : "23°01′39″ N · 72°35′13″ E"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }
            }
        }

        // ================= BOTTOM-RIGHT CORNERSTONE: THEME SWITCHER =================
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 22
            iconSymbol: Theme.darkMode ? "󰖔" : "󰖙"
            onClicked: Theme.toggleDarkMode()
            onRightClicked: Theme.toggleDrawer("theme")
        }
    }
}
