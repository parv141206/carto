pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import "."

// =============================================================================
// DISPLAYS — external output control (HDMI, DisplayPort, projectors, smart
// boards) and presentation mode.
//
// Two sources of truth, because neither alone is enough:
//
//   * `hyprctl -j monitors all` describes outputs Hyprland is currently
//     driving, with their modes, position, scale and mirror state. It does NOT
//     list a connector with nothing plugged into it.
//   * /sys/class/drm/*/status lists every physical connector on every GPU and
//     whether a cable is present. This is what tells us an HDMI lead was just
//     plugged in, even before Hyprland has a mode for it.
//
// On this machine the HDMI port is wired to the discrete GPU (card1/nvidia)
// while the panel is on the iGPU (card2/i915). Hyprland already registers both
// DRM devices, so nothing here touches drivers or modules — it only issues
// `hyprctl keyword monitor` commands, exactly what a user would type.
// =============================================================================
QtObject {
    id: displays

    // ---------------------------------------------------------------- state
    // Outputs Hyprland is driving right now (parsed hyprctl JSON).
    property var monitors: []
    // Every physical connector: { name, connected, card, isInternal }
    property var connectors: []
    property bool refreshing: false
    property string lastError: ""

    // Presentation mode: mirrored to the external screen, no sleep, no popups.
    property bool presentationMode: false
    // Saved so leaving presentation mode restores what was there before.
    property bool savedDoNotDisturb: false
    property bool savedNightLight: false

    readonly property string internalName: {
        for (var i = 0; i < connectors.length; i++) {
            if (connectors[i].isInternal)
                return connectors[i].name;

        }
        return "eDP-1";
    }

    // First connected connector that is not the laptop panel.
    readonly property string externalName: {
        for (var i = 0; i < connectors.length; i++) {
            if (!connectors[i].isInternal && connectors[i].connected)
                return connectors[i].name;

        }
        return "";
    }

    readonly property bool externalConnected: externalName !== ""

    // Is the external output actually being driven (not just plugged in)?
    readonly property bool externalActive: {
        var m = monitorByName(externalName);
        return m !== null && !m.disabled;
    }

    readonly property bool mirroring: {
        var m = monitorByName(externalName);
        return m !== null && m.mirrorOf !== undefined && m.mirrorOf !== "none" && m.mirrorOf !== "";
    }

    // "none" | "mirror" | "extend" | "external-only" | "internal-only"
    readonly property string layout: {
        if (!externalConnected)
            return "none";

        var ext = monitorByName(externalName);
        var int_ = monitorByName(internalName);
        var extOn = ext !== null && !ext.disabled;
        var intOn = int_ !== null && !int_.disabled;
        if (extOn && !intOn)
            return "external-only";

        if (!extOn && intOn)
            return "internal-only";

        if (extOn && intOn)
            return mirroring ? "mirror" : "extend";

        return "none";
    }

    function monitorByName(name) {
        if (!name || name === "")
            return null;

        for (var i = 0; i < monitors.length; i++) {
            if (monitors[i].name === name)
                return monitors[i];

        }
        return null;
    }

    function connectorByName(name) {
        for (var i = 0; i < connectors.length; i++) {
            if (connectors[i].name === name)
                return connectors[i];

        }
        return null;
    }

    // Modes Hyprland reports for an output, newest first. Empty while the
    // output is disabled, in which case callers should fall back to "preferred".
    function modesFor(name) {
        var m = monitorByName(name);
        return (m && m.availableModes) ? m.availableModes : [];
    }

    // Parse "1920x1080@60.01Hz" into { w, h, hz, text }.
    function parseMode(text) {
        var match = /^(\d+)x(\d+)@([\d.]+)/.exec(String(text));
        if (!match)
            return null;

        return {
            "w": parseInt(match[1]),
            "h": parseInt(match[2]),
            "hz": parseFloat(match[3]),
            "text": String(text)
        };
    }

    // The mode most likely to be accepted by a projector or smart board:
    // 1920x1080@60 if offered, else the highest 60Hz-ish mode, else preferred.
    function safeModeFor(name) {
        var modes = modesFor(name);
        var best = null;
        for (var i = 0; i < modes.length; i++) {
            var mode = parseMode(modes[i]);
            if (!mode)
                continue;

            if (mode.w === 1920 && mode.h === 1080 && mode.hz < 65 && mode.hz > 55)
                return mode.text;

            // Otherwise prefer the largest mode at a conservative refresh rate.
            if (mode.hz <= 62 && (!best || (mode.w * mode.h) > (best.w * best.h)))
                best = mode;

        }
        return best ? best.text : "preferred";
    }

    // ------------------------------------------------------------- applying
    // Every change goes through `hyprctl keyword monitor`, which is exactly
    // what a user would type by hand and is reverted by a Hyprland reload.
    function applyMonitor(spec) {
        if (Theme.dryRun) {
            console.log("[Displays] (dry run) monitor", spec);
            return ;
        }
        Quickshell.execDetached(["hyprctl", "keyword", "monitor", spec]);
        refreshSoon();
    }

    function disableOutput(name) {
        applyMonitor(name + ",disable");
    }

    function enableOutput(name, mode, scale) {
        var m = mode && mode !== "" ? mode : "preferred";
        var s = scale && scale > 0 ? scale : 1;
        applyMonitor(name + "," + m + ",auto," + s);
    }

    // --- Layout presets ------------------------------------------------------
    function setMirror() {
        if (!externalConnected)
            return ;

        // Mirror the panel onto the external screen at a safe mode.
        enableOutput(internalName, "preferred", 1);
        applyMonitor(externalName + "," + safeModeFor(externalName) + ",auto,1,mirror," + internalName);
    }

    function setExtend(direction) {
        if (!externalConnected)
            return ;

        enableOutput(internalName, "preferred", 1);
        var placement = "auto";
        if (direction === "left")
            placement = "auto-left";
        else if (direction === "right")
            placement = "auto-right";
        else if (direction === "up")
            placement = "auto-up";
        else if (direction === "down")
            placement = "auto-down";
        applyMonitor(externalName + "," + safeModeFor(externalName) + "," + placement + ",1");
    }

    function setExternalOnly() {
        if (!externalConnected)
            return ;

        applyMonitor(externalName + "," + safeModeFor(externalName) + ",0x0,1");
        disableOutput(internalName);
    }

    function setInternalOnly() {
        enableOutput(internalName, "preferred", 1);
        if (externalConnected)
            disableOutput(externalName);

    }

    function setMode(name, mode) {
        var m = monitorByName(name);
        var scale = m ? m.scale : 1;
        var mirrorOf = (m && m.mirrorOf && m.mirrorOf !== "none") ? (",mirror," + m.mirrorOf) : "";
        var pos = m ? (m.x + "x" + m.y) : "auto";
        applyMonitor(name + "," + mode + "," + pos + "," + scale + mirrorOf);
    }

    function setScale(name, scale) {
        var m = monitorByName(name);
        if (!m)
            return ;

        var mode = m.width + "x" + m.height + "@" + m.refreshRate.toFixed(2);
        var mirrorOf = (m.mirrorOf && m.mirrorOf !== "none") ? (",mirror," + m.mirrorOf) : "";
        applyMonitor(name + "," + mode + "," + m.x + "x" + m.y + "," + scale + mirrorOf);
    }

    // --- Presentation mode ---------------------------------------------------
    // One action for "I am about to present": mirror to the external screen at
    // a mode projectors accept, stop the machine sleeping mid-talk, and stop
    // notification popups appearing on the big screen.
    function enterPresentationMode() {
        if (!externalConnected) {
            lastError = "No external display is connected.";
            return ;
        }
        savedDoNotDisturb = Theme.doNotDisturb;
        savedNightLight = Theme.nightLightActive;
        Theme.doNotDisturb = true;
        if (Theme.nightLightActive)
            Theme.runTool("carto-nightlight-toggle", []);

        setMirror();
        presentationMode = true;
    }

    function exitPresentationMode() {
        Theme.doNotDisturb = savedDoNotDisturb;
        if (savedNightLight && !Theme.nightLightActive)
            Theme.runTool("carto-nightlight-toggle", []);

        presentationMode = false;
        refreshSoon();
    }

    function togglePresentationMode() {
        if (presentationMode)
            exitPresentationMode();
        else
            enterPresentationMode();
    }

    // -------------------------------------------------------------- refresh
    function refresh() {
        connectorScan.running = true;
        monitorProc.running = true;
    }

    function refreshSoon() {
        refreshTimer.restart();
    }

    // When a cable appears, surface the control panel straight away. On stage
    // you plug in and the chooser is already open — no hunting for a button.
    onExternalConnectedChanged: {
        if (externalConnected) {
            refreshSoon();
            if (Theme.activeDrawer === "")
                Theme.activeDrawer = "displays";

        } else if (presentationMode) {
            // Cable pulled while presenting: restore the laptop and stand down.
            setInternalOnly();
            exitPresentationMode();
        }
    }
    Component.onCompleted: {
        connectorScan.running = true;
        monitorProc.running = true;
    }

    // --- hyprctl monitors ----------------------------------------------------
    property Process monitorProc: Process {
        command: ["hyprctl", "-j", "monitors", "all"]
        running: false
        onExited: function(code) {
            displays.refreshing = false;
            if (code !== 0)
                displays.lastError = "hyprctl monitors failed (exit " + code + ")";

        }

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var parsed = JSON.parse(text);
                    displays.monitors = parsed;
                    displays.lastError = "";
                } catch (e) {
                    displays.lastError = "Could not parse hyprctl output: " + e;
                }
            }
        }

    }

    // --- DRM connector scan ---------------------------------------------------
    // A tiny shell loop is the only practical way to read a directory of
    // sysfs files; Quickshell has no directory API for them.
    property Process connectorScan: Process {
        command: ["sh", "-c", "for f in /sys/class/drm/card*-*/status; do d=${f%/status}; echo \"${d##*/} $(cat \"$f\" 2>/dev/null)\"; done"]
        running: false

        stdout: StdioCollector {
            onStreamFinished: {
                var found = [];
                var lines = text.split("\n");
                for (var i = 0; i < lines.length; i++) {
                    var line = lines[i].trim();
                    if (line === "")
                        continue;

                    var parts = line.split(" ");
                    if (parts.length < 2)
                        continue;

                    var full = parts[0];
                    var status = parts[1];
                    var dash = full.indexOf("-");
                    var card = dash > 0 ? full.substring(0, dash) : "";
                    var name = dash > 0 ? full.substring(dash + 1) : full;
                    found.push({
                        "name": name,
                        "card": card,
                        "connected": status === "connected",
                        "isInternal": name.indexOf("eDP") === 0 || name.indexOf("LVDS") === 0 || name.indexOf("DSI") === 0
                    });
                }
                displays.connectors = found;
            }
        }

    }

    property Timer refreshTimer: Timer {
        interval: 450
        repeat: false
        onTriggered: {
            displays.connectorScan.running = true;
            displays.monitorProc.running = true;
        }
    }

    // Poll connectors periodically: a cable can be plugged into a connector
    // Hyprland is not driving, which produces no Hyprland event at all.
    // Poll briskly while waiting for a lead to appear, lazily once one is in —
    // at that point Hyprland's own monitorremoved event does the work.
    property Timer connectorPoll: Timer {
        interval: displays.externalConnected ? 10000 : 2000
        repeat: true
        running: true
        onTriggered: displays.connectorScan.running = true
    }

    // React immediately to Hyprland's own hotplug events.
    property Connections hyprEvents: Connections {
        function onRawEvent(event) {
            var name = event.name;
            if (name === "monitoradded" || name === "monitorremoved" || name === "monitoraddedv2" || name === "monitorremovedv2")
                displays.refreshSoon();

        }

        target: Hyprland
    }

}
