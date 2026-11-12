import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import ".."
import "."
import "../widgets"

PanelWindow {
    id: topWindow

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: Theme.frameThickness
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

    // Ruler calibration ticks along the bottom boundary
    RulerTicks {
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: Theme.frameThickness
            rightMargin: Theme.frameThickness
        }
        height: 12
        orientation: "horizontal"
        edge: "bottom"
    }

    // ================= LITERAL CENTER: DATE/TIME (ALIGNED WITH PHYSICAL WEBCAM AT X = SCREEN_WIDTH / 2) =================
    RowLayout {
        anchors.centerIn: parent
        z: 20
        spacing: 8

        Text {
            id: clockText
            color: Theme.inkPrimary
            font.family: Theme.fontTitle
            font.pixelSize: 13
            font.bold: true

            Timer {
                interval: 1000
                running: true
                repeat: true
                triggeredOnStart: true
                onTriggered: {
                    var d = new Date();
                    clockText.text = Qt.formatDateTime(d, "hh:mm:ss AP  •  ddd dd MMM");
                }
            }
        }
    }

    // Top Bar Live System Stats & Sliders State
    property real currentVolume: 0.50
    property real currentBrightness: 1.00
    property string liveCpu: "10%"
    property string liveCpuTemp: "50°C"
    property string liveGpuTemp: "48°C"
    property string liveRam: "4.0G"
    property bool liveMicActive: false

    Process {
        id: statsProcess
        command: ["/home/parv/.local/bin/carto-system-monitor"]
        running: false
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) {
                var trimmed = line.trim();
                if (!trimmed) return;
                try {
                    var data = JSON.parse(trimmed);
                    if (data.vol !== undefined) topWindow.currentVolume = Math.max(0.0, Math.min(1.0, data.vol));
                    if (data.bright !== undefined) topWindow.currentBrightness = Math.max(0.0, Math.min(1.0, data.bright));
                    if (data.cpu !== undefined) topWindow.liveCpu = data.cpu;
                    if (data.cputemp !== undefined) topWindow.liveCpuTemp = data.cputemp;
                    if (data.gputemp !== undefined) topWindow.liveGpuTemp = data.gputemp;
                    if (data.ram !== undefined) topWindow.liveRam = data.ram;
                    if (data.mic !== undefined) topWindow.liveMicActive = data.mic;
                    if (data.ssid !== undefined) Theme.systemSsid = data.ssid;
                    if (data.bt !== undefined) Theme.systemBt = data.bt;
                    if (data.disk !== undefined) Theme.systemDisk = data.disk;
                    if (data.sink !== undefined) Theme.systemAudioSink = data.sink;
                    if (data.sink_icon !== undefined) Theme.systemAudioSinkIcon = data.sink_icon;
                    if (data.net_down !== undefined) Theme.systemNetDown = data.net_down;
                    if (data.net_up !== undefined) Theme.systemNetUp = data.net_up;
                    if (data.weather !== undefined) Theme.systemWeather = data.weather;
                    if (data.nightlight !== undefined) Theme.nightLightActive = data.nightlight;
                    if (data.coords !== undefined) Theme.systemCoords = data.coords;
                    if (data.rec !== undefined) Theme.screenRecordingActive = data.rec;
                    if (data.rec_time !== undefined) Theme.screenRecordingTime = data.rec_time;
                    if (data.uptime !== undefined) Theme.systemUptime = data.uptime;
                    if (data.ip !== undefined) Theme.systemLocalIp = data.ip;
                    if (data.hz !== undefined) Theme.systemRefreshRate = data.hz;
                    if (data.kernel !== undefined) Theme.systemKernel = data.kernel;
                    if (data.wall !== undefined && data.wall !== "" && data.wall !== Theme.wallpaperPath) {
                        Theme.wallpaperPath = data.wall;
                    }
                } catch(e) {}
            }
        }
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            if (!statsProcess.running) {
                statsProcess.running = true;
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ================= TOP-LEFT CORNERSTONE: ARCH SEAL =================
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 24
            iconSymbol: "󰣇"
            onClicked: Quickshell.execDetached(["rofi", "-show", "drun", "-theme", "/home/parv/.config/rofi/carto.rasi"])
        }

        // ================= INLINE VOLUME & BRIGHTNESS SLIDERS =================
        RowLayout {
            Layout.leftMargin: 12
            Layout.alignment: Qt.AlignVCenter
            spacing: 14

            // Volume Inline Slider
            RowLayout {
                spacing: 7

                Text {
                    text: topWindow.currentVolume === 0 ? "󰝟" : (topWindow.currentVolume < 0.3 ? "󰕿" : (topWindow.currentVolume < 0.7 ? "󰖀" : "󰕾"))
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 17
                }

                // Tactile Volume Slider Groove
                Rectangle {
                    id: volSliderTrack
                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 6
                    radius: 0
                    color: Theme.paperBase
                    border.color: Theme.frameBorder
                    border.width: 1

                    // Filled Bar
                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * topWindow.currentVolume
                        radius: 0
                        color: Theme.accentBrass
                    }

                    // Draggable Pip
                    Rectangle {
                        x: Math.max(0, Math.min(volSliderTrack.width - 6, (volSliderTrack.width * topWindow.currentVolume) - 3))
                        anchors.verticalCenter: parent.verticalCenter
                        width: 6
                        height: 10
                        radius: 0
                        color: Theme.inkPrimary
                        border.color: Theme.frameBorder
                        border.width: 1
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true

                        function updateVol(mouse) {
                            var pct = Math.max(0.0, Math.min(1.0, mouse.x / volSliderTrack.width));
                            topWindow.currentVolume = pct;
                            // Update system volume via pipewire/wpctl
                            Quickshell.execDetached(["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", Math.round(pct * 100) + "%"]);
                        }

                        onPressed: updateVol(mouse)
                        onPositionChanged: if (pressed) updateVol(mouse)
                    }
                }

                Text {
                    text: Math.round(topWindow.currentVolume * 100) + "%"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.bold: true
                }

                // Audio Sink Badge
                RowLayout {
                    spacing: 4
                    Text {
                        text: Theme.systemAudioSinkIcon
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                    }
                    Text {
                        text: Theme.systemAudioSink
                        color: Theme.inkSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.frameBorder
                opacity: 0.5
            }

            // Brightness Inline Slider
            RowLayout {
                spacing: 7

                Text {
                    text: "󰃠"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 17
                }

                // Tactile Brightness Slider Groove
                Rectangle {
                    id: brightSliderTrack
                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 6
                    radius: 0
                    color: Theme.paperBase
                    border.color: Theme.frameBorder
                    border.width: 1

                    // Filled Bar
                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * topWindow.currentBrightness
                        radius: 0
                        color: Theme.accentBrass
                    }

                    // Draggable Pip
                    Rectangle {
                        x: Math.max(0, Math.min(brightSliderTrack.width - 6, (brightSliderTrack.width * topWindow.currentBrightness) - 3))
                        anchors.verticalCenter: parent.verticalCenter
                        width: 6
                        height: 10
                        radius: 0
                        color: Theme.inkPrimary
                        border.color: Theme.frameBorder
                        border.width: 1
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        preventStealing: true

                        function updateBright(mouse) {
                            var pct = Math.max(0.05, Math.min(1.0, mouse.x / brightSliderTrack.width));
                            topWindow.currentBrightness = pct;
                            Quickshell.execDetached(["brightnessctl", "set", Math.round(pct * 100) + "%"]);
                        }

                        onPressed: updateBright(mouse)
                        onPositionChanged: if (pressed) updateBright(mouse)
                    }
                }

                Text {
                    text: Math.round(topWindow.currentBrightness * 100) + "%"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        Item { Layout.fillWidth: true } // Center Spacer

        // ================= STATS & PRIVACY INDICATOR (MONOCHROMATIC) =================
        RowLayout {
            Layout.rightMargin: 12
            Layout.alignment: Qt.AlignVCenter
            spacing: 12

            // Screen Recording Live Banner & Timer
            Item {
                visible: Theme.screenRecordingActive
                Layout.preferredWidth: recLayout.implicitWidth
                Layout.preferredHeight: 24

                RowLayout {
                    id: recLayout
                    anchors.centerIn: parent
                    spacing: 6

                    Rectangle {
                        width: 9
                        height: 9
                        radius: 4.5
                        color: Theme.accentAlert
                        SequentialAnimation on opacity {
                            loops: Animation.Infinite
                            PropertyAnimation { from: 0.2; to: 1.0; duration: 500; easing.type: Easing.InOutQuad }
                            PropertyAnimation { from: 1.0; to: 0.2; duration: 500; easing.type: Easing.InOutQuad }
                        }
                    }

                    Text {
                        text: "REC " + Theme.screenRecordingTime
                        color: Theme.accentAlert
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                        font.bold: true
                        font.letterSpacing: 1
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Quickshell.execDetached(["/home/parv/.local/bin/carto-record"])
                }
            }

            Rectangle {
                visible: Theme.screenRecordingActive
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.accentAlert
                opacity: 0.6
            }

            // Camera / Mic Privacy Indicator (Only visible when mic is actively recording!)
            RowLayout {
                spacing: 6
                visible: topWindow.liveMicActive

                Rectangle {
                    width: 8
                    height: 8
                    radius: 0
                    color: Theme.accentAlert
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        PropertyAnimation { from: 0.3; to: 1.0; duration: 900; easing.type: Easing.InOutQuad }
                        PropertyAnimation { from: 1.0; to: 0.3; duration: 900; easing.type: Easing.InOutQuad }
                    }
                }
                Text {
                    text: "MIC REC"
                    color: Theme.accentAlert
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Rectangle {
                visible: topWindow.liveMicActive
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.frameBorder
                opacity: 0.5
            }

            // Group 1: Storage & Memory Telemetry
            RowLayout {
                spacing: 10

                // Storage (Disk)
                RowLayout {
                    spacing: 4
                    Text {
                        text: "󰋊"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }
                    Text {
                        text: Theme.systemDisk !== "" ? Theme.systemDisk : "7.4G"
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }

                // RAM
                RowLayout {
                    spacing: 4
                    Text {
                        text: "󰍛"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }
                    Text {
                        text: topWindow.liveRam
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }
            }

            // Divider 1
            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Group 2: Compute & Thermals Telemetry
            RowLayout {
                spacing: 10

                // CPU & CPU Temp
                RowLayout {
                    spacing: 5
                    Text {
                        text: "󰻠"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }
                    Text {
                        text: topWindow.liveCpu + " " + topWindow.liveCpuTemp
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }

                // GPU Temp
                RowLayout {
                    spacing: 5
                    Text {
                        text: "󰢮"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }
                    Text {
                        text: topWindow.liveGpuTemp
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }
                }
            }

            // Divider 2
            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Group 3: Battery & Power
            RowLayout {
                spacing: 4
                Text {
                    text: (UPower.displayDevice && UPower.displayDevice.charging) ? "󰂄" : "󰁹"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                }
                Text {
                    text: (UPower.displayDevice && UPower.displayDevice.ready)
                          ? Math.round(UPower.displayDevice.percentage * 100) + "%"
                          : "100%"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }

        // ================= TOP-RIGHT CORNERSTONE: POWER SEAL =================
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 24
            iconSymbol: "󰐥"
            isActive: Theme.activeDrawer === "power"
            onClicked: Theme.toggleDrawer("power")
        }
    }
}
