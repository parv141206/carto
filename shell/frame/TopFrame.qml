import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland
import ".."
import "."
import "../widgets"

// =============================================================================
// TOP FRAME — launcher seal, volume & brightness, telemetry, power seal.
// =============================================================================
PanelWindow {
    id: topWindow

    // Volume is read straight from PipeWire rather than polled, so the slider
    // tracks the system instantly and dragging spawns no processes.
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var sinkAudio: sink ? sink.audio : null
    readonly property real currentVolume: sinkAudio ? Math.max(0, Math.min(1, sinkAudio.volume)) : 0
    readonly property bool muted: sinkAudio ? sinkAudio.muted : false

    property real currentBrightness: 1
    // Pending brightness write, flushed by brightnessTimer.
    property real pendingBrightness: -1
    property string liveCpu: ""
    property string liveRam: ""
    property bool liveMicActive: false

    function setVolume(pct) {
        if (sinkAudio) {
            sinkAudio.muted = false;
            sinkAudio.volume = Math.max(0, Math.min(1, pct));
        }
    }

    // Coalesce brightness writes: dragging must not spawn brightnessctl per pixel.
    function setBrightness(pct) {
        currentBrightness = Math.max(0.05, Math.min(1, pct));
        pendingBrightness = currentBrightness;
        if (!brightnessTimer.running)
            brightnessTimer.start();

    }

    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusiveZone: Theme.frameThickness
    implicitHeight: Theme.frameThickness
    color: Theme.frameBase

    anchors {
        top: true
        left: true
        right: true
    }

    // Keep the PipeWire sink node bound so its volume stays live.
    PwObjectTracker {
        objects: topWindow.sink ? [topWindow.sink] : []
    }

    Timer {
        id: brightnessTimer

        interval: 60
        repeat: false
        onTriggered: {
            if (topWindow.pendingBrightness >= 0) {
                Quickshell.execDetached(["brightnessctl", "set", Math.round(topWindow.pendingBrightness * 100) + "%"]);
                topWindow.pendingBrightness = -1;
            }
        }
    }

    // ================= SYSTEM TELEMETRY FEED ================================
    Process {
        id: statsProcess

        command: [Theme.localBin + "/carto-system-monitor"]
        running: false
        // If the monitor dies, back off instead of respawning every 2s forever.
        onExited: function(exitCode) {
            if (exitCode !== 0)
                monitorRetry.interval = Math.min(60000, monitorRetry.interval * 2);
            else
                monitorRetry.interval = 2000;
            monitorRetry.restart();
        }

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) {
                var trimmed = line.trim();
                if (!trimmed)
                    return ;

                var data;
                try {
                    data = JSON.parse(trimmed);
                } catch (e) {
                    return ;
                }
                if (data.bright !== undefined && topWindow.pendingBrightness < 0)
                    topWindow.currentBrightness = Math.max(0, Math.min(1, data.bright));

                if (data.cpu !== undefined)
                    topWindow.liveCpu = data.cpu;

                if (data.ram !== undefined)
                    topWindow.liveRam = data.ram;

                if (data.mic !== undefined)
                    topWindow.liveMicActive = data.mic;

                if (data.cputemp !== undefined)
                    Theme.systemCpuTemp = data.cputemp;

                if (data.gputemp !== undefined)
                    Theme.systemGpuTemp = data.gputemp;

                if (data.ssid !== undefined)
                    Theme.systemSsid = data.ssid;

                if (data.bt !== undefined)
                    Theme.systemBt = data.bt;

                if (data.disk !== undefined)
                    Theme.systemDisk = data.disk;

                if (data.sink !== undefined)
                    Theme.systemAudioSink = data.sink;

                if (data.sink_icon !== undefined)
                    Theme.systemAudioSinkIcon = data.sink_icon;

                if (data.net_down !== undefined)
                    Theme.systemNetDown = data.net_down;

                if (data.net_up !== undefined)
                    Theme.systemNetUp = data.net_up;

                if (data.weather !== undefined)
                    Theme.systemWeather = data.weather;

                if (data.nightlight !== undefined)
                    Theme.nightLightActive = data.nightlight;

                if (data.coords !== undefined)
                    Theme.systemCoords = data.coords;

                if (data.rec !== undefined)
                    Theme.screenRecordingActive = data.rec;

                if (data.rec_time !== undefined)
                    Theme.screenRecordingTime = data.rec_time;

                if (data.uptime !== undefined)
                    Theme.systemUptime = data.uptime;

                if (data.ip !== undefined)
                    Theme.systemLocalIp = data.ip;

                if (data.hz !== undefined)
                    Theme.systemRefreshRate = data.hz;

                if (data.kernel !== undefined)
                    Theme.systemKernel = data.kernel;

                if (data.wall !== undefined && data.wall !== "" && data.wall !== Theme.wallpaperPath)
                    Theme.wallpaperPath = data.wall;

            }
        }

    }

    Timer {
        id: monitorRetry

        interval: 2000
        repeat: false
        running: true
        triggeredOnStart: false
        onTriggered: {
            if (!statsProcess.running)
                statsProcess.running = true;

        }
    }

    Component.onCompleted: statsProcess.running = true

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

    // Ruler ticks along the inner (bottom) boundary, spanning the viewport.
    RulerTicks {
        height: 12
        orientation: "horizontal"
        edge: "bottom"

        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: Theme.frameThickness
            rightMargin: Theme.frameThickness
        }

    }

    // ================= LITERAL CENTRE: DATE / TIME ==========================
    Text {
        id: clockText

        anchors.centerIn: parent
        z: 20
        color: Theme.inkPrimary
        font.family: Theme.fontTitle
        font.pixelSize: 13
        font.bold: true

        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: clockText.text = Qt.formatDateTime(new Date(), "hh:mm:ss AP  •  ddd dd MMM")
        }

    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        // ================= TOP-LEFT CORNERSTONE: ARCH SEAL =================
        // Left click opens the in-shell launcher; right click falls back to rofi.
        TactileIcon {
            Layout.preferredWidth: Theme.frameThickness
            Layout.preferredHeight: Theme.frameThickness
            isCorner: true
            iconSize: 24
            iconSymbol: "󰣇"
            isActive: Theme.activeDrawer === "launcher"
            onClicked: Theme.toggleDrawer("launcher")
            onRightClicked: Theme.launchRofi()
        }

        // ================= VOLUME & BRIGHTNESS SLIDERS =====================
        RowLayout {
            Layout.leftMargin: 12
            Layout.alignment: Qt.AlignVCenter
            Layout.maximumWidth: Math.max(0, (topWindow.width / 2) - clockText.width / 2 - Theme.frameThickness - 24)
            spacing: 14

            // --- Volume ---
            RowLayout {
                spacing: 7

                Text {
                    text: topWindow.muted || topWindow.currentVolume === 0 ? "󰝟" : (topWindow.currentVolume < 0.3 ? "󰕿" : (topWindow.currentVolume < 0.7 ? "󰖀" : "󰕾"))
                    color: topWindow.muted ? Theme.inkMuted : Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 17

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (topWindow.sinkAudio)
                                topWindow.sinkAudio.muted = !topWindow.sinkAudio.muted;

                        }
                    }

                }

                Rectangle {
                    id: volSliderTrack

                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 6
                    radius: 0
                    color: Theme.paperBase
                    border.color: Theme.frameBorder
                    border.width: 1

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * topWindow.currentVolume
                        radius: 0
                        color: topWindow.muted ? Theme.inkMuted : Theme.accentBrass
                    }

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
                        onPressed: function(mouse) {
                            topWindow.setVolume(mouse.x / volSliderTrack.width);
                        }
                        onPositionChanged: function(mouse) {
                            if (pressed)
                                topWindow.setVolume(mouse.x / volSliderTrack.width);

                        }
                        onWheel: function(wheel) {
                            topWindow.setVolume(topWindow.currentVolume + (wheel.angleDelta.y > 0 ? 0.05 : -0.05));
                        }
                    }

                }

                Text {
                    text: Math.round(topWindow.currentVolume * 100) + "%"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.bold: true
                }

                // Audio sink badge
                RowLayout {
                    spacing: 4
                    visible: Theme.systemAudioSink !== ""

                    Text {
                        text: Theme.systemAudioSinkIcon
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                    }

                    Text {
                        Layout.maximumWidth: 110
                        elide: Text.ElideRight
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

            // --- Brightness ---
            RowLayout {
                spacing: 7

                Text {
                    text: "󰃠"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 17
                }

                Rectangle {
                    id: brightSliderTrack

                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 6
                    radius: 0
                    color: Theme.paperBase
                    border.color: Theme.frameBorder
                    border.width: 1

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: parent.width * topWindow.currentBrightness
                        radius: 0
                        color: Theme.accentBrass
                    }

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
                        onPressed: function(mouse) {
                            topWindow.setBrightness(mouse.x / brightSliderTrack.width);
                        }
                        onPositionChanged: function(mouse) {
                            if (pressed)
                                topWindow.setBrightness(mouse.x / brightSliderTrack.width);

                        }
                        onWheel: function(wheel) {
                            topWindow.setBrightness(topWindow.currentBrightness + (wheel.angleDelta.y > 0 ? 0.05 : -0.05));
                        }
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

        Item {
            Layout.fillWidth: true
        }

        // ================= TELEMETRY & PRIVACY INDICATORS ==================
        RowLayout {
            Layout.rightMargin: 12
            Layout.alignment: Qt.AlignVCenter
            spacing: 12

            // Screen recording banner
            RowLayout {
                spacing: 6
                visible: Theme.screenRecordingActive

                Rectangle {
                    width: 9
                    height: 9
                    radius: 4.5
                    color: Theme.accentAlert

                    SequentialAnimation on opacity {
                        running: Theme.screenRecordingActive
                        loops: Animation.Infinite

                        PropertyAnimation {
                            from: 0.2
                            to: 1
                            duration: 500
                            easing.type: Easing.InOutQuad
                        }

                        PropertyAnimation {
                            from: 1
                            to: 0.2
                            duration: 500
                            easing.type: Easing.InOutQuad
                        }

                    }

                }

                Text {
                    text: "REC " + Theme.screenRecordingTime
                    color: Theme.accentAlert
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 1

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.runTool("carto-record", [])
                    }

                }

            }

            // Microphone privacy indicator
            RowLayout {
                spacing: 6
                visible: topWindow.liveMicActive

                Rectangle {
                    width: 8
                    height: 8
                    radius: 0
                    color: Theme.accentAlert

                    SequentialAnimation on opacity {
                        running: topWindow.liveMicActive
                        loops: Animation.Infinite

                        PropertyAnimation {
                            from: 0.3
                            to: 1
                            duration: 900
                            easing.type: Easing.InOutQuad
                        }

                        PropertyAnimation {
                            from: 1
                            to: 0.3
                            duration: 900
                            easing.type: Easing.InOutQuad
                        }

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

            // Storage & memory
            RowLayout {
                spacing: 10

                RowLayout {
                    spacing: 4
                    visible: Theme.systemDisk !== ""

                    Text {
                        text: "󰋊"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    Text {
                        text: Theme.systemDisk
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }

                }

                RowLayout {
                    spacing: 4
                    visible: topWindow.liveRam !== ""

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

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Compute & thermals
            RowLayout {
                spacing: 10

                RowLayout {
                    spacing: 5
                    visible: topWindow.liveCpu !== ""

                    Text {
                        text: "󰻠"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    Text {
                        text: topWindow.liveCpu + (Theme.systemCpuTemp !== "" ? (" " + Theme.systemCpuTemp) : "")
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }

                }

                RowLayout {
                    spacing: 5
                    visible: Theme.systemGpuTemp !== ""

                    Text {
                        text: "󰢮"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                    }

                    Text {
                        text: Theme.systemGpuTemp
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 12
                    }

                }

            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 14
                color: Theme.frameBorder
                opacity: 0.4
            }

            // Battery
            RowLayout {
                spacing: 4

                readonly property var battery: UPower.displayDevice
                readonly property bool hasBattery: battery && battery.ready && battery.isLaptopBattery
                // Prefer the energy ratio: it is unambiguous. `percentage` is
                // reported as 0..1 by some backends and 0..100 by others, and
                // guessing from its magnitude misreads a battery at 1%.
                readonly property int percent: {
                    if (!hasBattery)
                        return -1;

                    if (battery.energyCapacity > 0)
                        return Math.round(Math.max(0, Math.min(1, battery.energy / battery.energyCapacity)) * 100);

                    var p = battery.percentage;
                    return Math.round(p <= 1 ? p * 100 : p);
                }

                visible: hasBattery

                Text {
                    text: (parent.battery && parent.battery.state === UPowerDeviceState.Charging) ? "󰂄" : "󰁹"
                    color: parent.percent >= 0 && parent.percent <= 15 ? Theme.accentAlert : Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                }

                Text {
                    text: parent.percent + "%"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    font.bold: true
                }

            }

        }

        // ================= TOP-RIGHT CORNERSTONE: POWER SEAL ===============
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
