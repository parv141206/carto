import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import Quickshell.Wayland
import ".."
import "."
import "../widgets"

// =============================================================================
// BOTTOM FRAME — settings seal, environment telemetry, MPRIS transport,
// theme seal.
// =============================================================================
PanelWindow {
    id: bottomWindow

    // Single source for the active player; every control below reuses it.
    readonly property var player: (Mpris.players.values.length > 0) ? Mpris.players.values[0] : null
    readonly property bool playing: player !== null && player.playbackState === MprisPlaybackState.Playing
    readonly property bool hasTrack: player !== null && player.length > 0 && player.positionSupported
    readonly property bool canSeek: player !== null && player.canSeek

    // Plain properties, not bindings: the poll timer writes these, and a
    // binding would be destroyed on first write and then never recover.
    property real trackPosition: 0
    property real trackLength: 0
    readonly property real trackProgress: (trackLength > 0) ? Math.max(0, Math.min(1, trackPosition / trackLength)) : 0

    readonly property real innerW: Math.max(0, width - (2 * Theme.frameThickness))

    function refreshPosition() {
        if (player && player.positionSupported) {
            trackPosition = player.position;
            trackLength = player.length;
        } else {
            trackPosition = 0;
            trackLength = 0;
        }
    }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness
    implicitHeight: Theme.frameThickness
    color: Theme.frameBase
    // Re-sync whenever the player itself changes, not just while playing.
    onPlayerChanged: refreshPosition()

    anchors {
        bottom: true
        left: true
        right: true
    }

    Timer {
        interval: 250
        running: bottomWindow.playing
        repeat: true
        triggeredOnStart: true
        onTriggered: bottomWindow.refreshPosition()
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

    // Ruler ticks along the inner (top) boundary, spanning the viewport.
    RulerTicks {
        height: 12
        orientation: "horizontal"
        edge: "top"

        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: Theme.frameThickness
            rightMargin: Theme.frameThickness
        }

    }

    // ================= MPRIS SCRUBBER ALONG THE TOP RULER ===================
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.leftMargin: Theme.frameThickness
        width: Math.max(0, bottomWindow.innerW * bottomWindow.trackProgress)
        height: 2
        color: Theme.accentBrass
        visible: bottomWindow.hasTrack
        z: 10
    }

    Item {
        anchors.top: parent.top
        anchors.topMargin: -1
        x: Theme.frameThickness + (bottomWindow.innerW * bottomWindow.trackProgress) - (width / 2)
        width: 12
        height: 12
        visible: bottomWindow.hasTrack
        z: 12

        Text {
            anchors.centerIn: parent
            text: "▲"
            color: Theme.accentBrass
            font.pixelSize: 9
        }

    }

    // Seek strip. Only grabs the pointer when there is actually a seekable
    // track, so it does not swallow clicks on the frame the rest of the time.
    MouseArea {
        id: rulerScrubberArea

        function seekTo(mouse) {
            if (!bottomWindow.canSeek || bottomWindow.trackLength <= 0)
                return ;

            var pct = Math.max(0, Math.min(1, mouse.x / width));
            bottomWindow.player.position = pct * bottomWindow.trackLength;
            bottomWindow.trackPosition = pct * bottomWindow.trackLength;
        }

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: Theme.frameThickness
        anchors.rightMargin: Theme.frameThickness
        height: 8
        enabled: bottomWindow.canSeek && bottomWindow.hasTrack
        visible: enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        z: 15
        onPressed: function(mouse) {
            seekTo(mouse);
        }
        onPositionChanged: function(mouse) {
            if (pressed)
                seekTo(mouse);

        }
    }

    // ================= LITERAL CENTRE: MPRIS TRANSPORT ======================
    RowLayout {
        anchors.centerIn: parent
        z: 20
        spacing: 12

        Text {
            text: "󰒮"
            color: bottomWindow.player ? Theme.inkPrimary : Theme.inkMuted
            font.family: Theme.fontMono
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                enabled: bottomWindow.player !== null
                cursorShape: Qt.PointingHandCursor
                onClicked: bottomWindow.player.previous()
            }

        }

        Rectangle {
            id: playButtonRoot

            width: 24
            height: 24
            radius: 12
            color: playMouse.containsMouse ? Theme.selectionBg : "transparent"
            border.color: Theme.frameBorder
            border.width: 1

            Canvas {
                id: playCanvas

                anchors.fill: parent
                renderStrategy: Canvas.Cooperative
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.fillStyle = bottomWindow.player ? Theme.inkPrimary : Theme.inkMuted;
                    var cx = width / 2;
                    var cy = height / 2;
                    if (bottomWindow.playing) {
                        ctx.fillRect(cx - 5, cy - 5, 3, 10);
                        ctx.fillRect(cx + 2, cy - 5, 3, 10);
                    } else {
                        ctx.beginPath();
                        ctx.moveTo(cx - 3.5, cy - 5.5);
                        ctx.lineTo(cx + 5.5, cy);
                        ctx.lineTo(cx - 3.5, cy + 5.5);
                        ctx.closePath();
                        ctx.fill();
                    }
                }

                Connections {
                    function onPlayingChanged() {
                        playCanvas.requestPaint();
                    }

                    function onPlayerChanged() {
                        playCanvas.requestPaint();
                    }

                    target: bottomWindow
                }

                Connections {
                    function onInkPrimaryChanged() {
                        playCanvas.requestPaint();
                    }

                    target: Theme
                }

            }

            MouseArea {
                id: playMouse

                anchors.fill: parent
                hoverEnabled: true
                enabled: bottomWindow.player !== null
                cursorShape: Qt.PointingHandCursor
                onClicked: bottomWindow.player.togglePlaying()
            }

        }

        Text {
            text: "󰒭"
            color: bottomWindow.player ? Theme.inkPrimary : Theme.inkMuted
            font.family: Theme.fontMono
            font.pixelSize: 16

            MouseArea {
                anchors.fill: parent
                enabled: bottomWindow.player !== null
                cursorShape: Qt.PointingHandCursor
                onClicked: bottomWindow.player.next()
            }

        }

        Text {
            Layout.maximumWidth: 320
            elide: Text.ElideRight
            text: {
                if (!bottomWindow.player || !bottomWindow.player.trackTitle)
                    return "No media playing";

                var artist = bottomWindow.player.trackArtist;
                return artist ? (bottomWindow.player.trackTitle + " — " + artist) : bottomWindow.player.trackTitle;
            }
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

        // ================= BOTTOM-LEFT CORNERSTONE: MASTER SETTINGS ========
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 22
            iconSymbol: "󰒓"
            isActive: Theme.activeDrawer === "settings"
            onClicked: Theme.toggleDrawer("settings")
        }

        // ================= WEATHER, IP, KERNEL =============================
        RowLayout {
            Layout.leftMargin: 12
            Layout.alignment: Qt.AlignVCenter
            spacing: 8

            RowLayout {
                spacing: 5
                visible: Theme.systemWeather !== ""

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
                visible: Theme.systemWeather !== "" && Theme.systemLocalIp !== ""
            }

            RowLayout {
                spacing: 4
                visible: Theme.systemLocalIp !== ""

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
                visible: Theme.systemKernel !== ""
            }

            RowLayout {
                spacing: 4
                visible: Theme.systemKernel !== ""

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

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        // ================= UPTIME, DISPLAY, COORDINATES ====================
        RowLayout {
            Layout.rightMargin: 12
            Layout.alignment: Qt.AlignVCenter
            spacing: 8

            RowLayout {
                spacing: 4
                visible: Theme.systemUptime !== ""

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

            // Real panel geometry, not a hardcoded resolution.
            RowLayout {
                spacing: 4

                Text {
                    text: "󰍹"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }

                Text {
                    text: Math.round(Theme.screenWidth) + "×" + Math.round(Theme.screenHeight) + (Theme.systemRefreshRate !== "" ? (" @ " + Theme.systemRefreshRate) : "")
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
                visible: Theme.systemCoords !== ""
            }

            RowLayout {
                spacing: 5
                visible: Theme.systemCoords !== ""

                Text {
                    text: "󰘳"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 13
                }

                Text {
                    text: Theme.systemCoords
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.letterSpacing: 1
                }

            }

        }

        // ================= BOTTOM-RIGHT CORNERSTONE: THEME SELECTOR ========
        // AGENTS.md section 4: this seal is the Theme Quick-Selector trigger.
        // Left click opens it; right click is the quick light/dark flip.
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 22
            iconSymbol: "󰸌"
            isActive: Theme.activeDrawer === "theme"
            onClicked: Theme.toggleDrawer("theme")
            onRightClicked: Theme.toggleDarkMode()
        }

    }

}
