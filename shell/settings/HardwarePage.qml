import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import ".."
import "."

// =============================================================================
// HARDWARE PAGE — display refresh and power profile.
//
// These controls act on the system. The previous version drew two rectangles
// that looked like refresh-rate buttons but carried no MouseArea, and a static
// GPU string that never reflected anything.
// =============================================================================
ColumnLayout {
    id: root

    readonly property var monitor: Hyprland.focusedMonitor
    readonly property string outputName: monitor && monitor.name ? monitor.name : ""
    readonly property real activeRefresh: monitor && monitor.refreshRate ? monitor.refreshRate : 0

    function applyRefreshRate(hz) {
        if (outputName === "" || Theme.dryRun)
            return ;

        Quickshell.execDetached(["hyprctl", "keyword", "monitor", outputName + ",preferred@" + hz + ",auto,1"]);
    }

    function profileLabel(p) {
        switch (p) {
        case PowerProfile.PowerSaver:
            return "Power Saver";
        case PowerProfile.Balanced:
            return "Balanced";
        case PowerProfile.Performance:
            return "Performance";
        default:
            return "Unknown";
        }
    }

    spacing: 20

    SettingHeading {
        text: "DISPLAY REFRESH"
    }

    SettingNote {
        text: outputName !== "" ? ("Driving " + outputName + " — currently " + Math.round(activeRefresh) + " Hz.") : "No Hyprland monitor detected; refresh switching is unavailable."
    }

    SettingChoice {
        label: ""
        chipWidth: 170
        enabled: root.outputName !== ""
        opacity: enabled ? 1 : 0.5
        // Match on the configured rates, allowing for fractional reporting.
        current: Math.abs(root.activeRefresh - Theme.refreshRatePowerSave) < 1.5 ? Theme.refreshRatePowerSave : (Math.abs(root.activeRefresh - Theme.refreshRateNormal) < 1.5 ? Theme.refreshRateNormal : -1)
        options: [{
            "value": Theme.refreshRateNormal,
            "label": "󰾆 " + Theme.refreshRateNormal + " Hz Native"
        }, {
            "value": Theme.refreshRatePowerSave,
            "label": "󰾅 " + Theme.refreshRatePowerSave + " Hz Saver"
        }]
        onPicked: function(value) {
            root.applyRefreshRate(value);
        }
    }

    SettingSlider {
        label: "Native refresh rate"
        valueText: Theme.refreshRateNormal + " Hz"
        from: 48
        to: 240
        stepSize: 1
        value: Theme.refreshRateNormal
        onMoved: function(v) {
            Theme.refreshRateNormal = Math.round(v);
        }
    }

    SettingSlider {
        label: "Power-saving refresh rate"
        valueText: Theme.refreshRatePowerSave + " Hz"
        from: 30
        to: 120
        stepSize: 1
        value: Theme.refreshRatePowerSave
        onMoved: function(v) {
            Theme.refreshRatePowerSave = Math.round(v);
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.frameBorder
        opacity: 0.4
    }

    SettingHeading {
        text: "POWER PROFILE"
    }

    SettingChoice {
        label: ""
        chipWidth: 160
        current: PowerProfiles.profile
        options: {
            var list = [{
                "value": PowerProfile.PowerSaver,
                "label": "󰌪 Power Saver"
            }, {
                "value": PowerProfile.Balanced,
                "label": "󰾆 Balanced"
            }];
            if (PowerProfiles.hasPerformanceProfile)
                list.push({
                "value": PowerProfile.Performance,
                "label": "󰓅 Performance"
            });

            return list;
        }
        onPicked: function(value) {
            PowerProfiles.profile = value;
        }
    }

    SettingNote {
        text: PowerProfiles.hasPerformanceProfile ? "" : "This machine's power-profiles-daemon does not expose a Performance profile."
        visible: text !== ""
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.frameBorder
        opacity: 0.4
    }

    SettingHeading {
        text: "SYSTEM"
    }

    // Live readout rather than a hardcoded description string.
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: sysGrid.implicitHeight + 24
        radius: 0
        color: Theme.paperBase
        border.color: Theme.frameBorder
        border.width: 1

        GridLayout {
            id: sysGrid

            anchors.fill: parent
            anchors.margins: 12
            columns: 2
            rowSpacing: 4
            columnSpacing: 18

            Repeater {
                model: [{
                    "k": "Output",
                    "v": root.outputName !== "" ? (root.outputName + " @ " + Math.round(root.activeRefresh) + "Hz") : "—"
                }, {
                    "k": "Resolution",
                    "v": Math.round(Theme.screenWidth) + " × " + Math.round(Theme.screenHeight)
                }, {
                    "k": "Kernel",
                    "v": Theme.systemKernel !== "" ? Theme.systemKernel : "—"
                }, {
                    "k": "Uptime",
                    "v": Theme.systemUptime !== "" ? Theme.systemUptime : "—"
                }, {
                    "k": "CPU temp",
                    "v": Theme.systemCpuTemp !== "" ? Theme.systemCpuTemp : "—"
                }, {
                    "k": "GPU temp",
                    "v": Theme.systemGpuTemp !== "" ? Theme.systemGpuTemp : "—"
                }, {
                    "k": "Power profile",
                    "v": root.profileLabel(PowerProfiles.profile)
                }, {
                    "k": "On battery",
                    "v": UPower.onBattery ? "yes" : "no"
                }]

                delegate: RowLayout {
                    required property var modelData

                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        Layout.preferredWidth: 110
                        text: parent.modelData.k
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }

                    Text {
                        Layout.fillWidth: true
                        text: parent.modelData.v
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        elide: Text.ElideRight
                    }

                }

            }

        }

    }

    SettingNote {
        text: "Carto renders on the Intel iGPU. The discrete GPU stays reserved for prime-run offload and is never touched by the shell."
    }

}
