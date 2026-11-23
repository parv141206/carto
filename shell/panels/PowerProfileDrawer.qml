import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.UPower
import ".."
import "../widgets"

// =============================================================================
// POWER PROFILE DRAWER — power-profiles-daemon, read and written natively.
//
// The refresh-rate switch targets whichever output Hyprland actually reports
// rather than a hardcoded connector name, and uses the rates from config.json.
// =============================================================================
CartoCard {
    id: powerProfilePanel

    readonly property var profiles: {
        var list = [{
            "profile": PowerProfile.PowerSaver,
            "label": "Power Saver",
            "desc": "Quiet and cool • " + Theme.refreshRatePowerSave + "Hz",
            "icon": "󰌪"
        }, {
            "profile": PowerProfile.Balanced,
            "label": "Balanced",
            "desc": "Dynamic scaling • " + Theme.refreshRateNormal + "Hz",
            "icon": "󰾆"
        }];
        // Only offer Performance when the daemon actually supports it.
        if (PowerProfiles.hasPerformanceProfile)
            list.push({
            "profile": PowerProfile.Performance,
            "label": "Ultra Performance",
            "desc": "Maximum clocks • " + Theme.refreshRateNormal + "Hz",
            "icon": "󰓅"
        });

        return list;
    }

    // Output to drive. Prefer the focused monitor Hyprland reports.
    readonly property string outputName: {
        if (Theme.primaryOutput !== "")
            return Theme.primaryOutput;

        var mon = Hyprland.focusedMonitor;
        return mon && mon.name ? mon.name : "";
    }

    function setProfile(profile) {
        PowerProfiles.profile = profile;
        applyRefreshRate(profile === PowerProfile.PowerSaver ? Theme.refreshRatePowerSave : Theme.refreshRateNormal);
    }

    function applyRefreshRate(hz) {
        if (outputName === "" || Theme.dryRun)
            return ;

        // "preferred" resolution keeps this correct on any panel.
        Quickshell.execDetached(["hyprctl", "keyword", "monitor", outputName + ",preferred@" + hz + ",auto,1"]);
    }

    title: "Power & Performance"
    subtitle: outputName !== "" ? ("Energy profiles • " + outputName) : "Energy profiles"
    iconSymbol: "󰾆"

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        Repeater {
            model: powerProfilePanel.profiles

            delegate: Rectangle {
                id: profileRow

                required property var modelData

                readonly property bool isCurrent: PowerProfiles.profile === modelData.profile

                Layout.fillWidth: true
                Layout.preferredHeight: 56
                radius: 0
                color: isCurrent ? Theme.accentBrass : (optMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: optMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: powerProfilePanel.setProfile(profileRow.modelData.profile)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: profileRow.modelData.icon
                        color: profileRow.isCurrent ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: profileRow.modelData.label
                            color: profileRow.isCurrent ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                        }

                        Text {
                            text: profileRow.modelData.desc
                            color: profileRow.isCurrent ? Theme.onAccentMuted : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }

                    }

                    Text {
                        text: profileRow.isCurrent ? "󰄬" : ""
                        color: Theme.onAccent
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                        font.bold: true
                    }

                }

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }

                }

            }

        }

        // Surface the reason when the daemon is throttling, instead of
        // silently showing a profile that is not in force.
        Text {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: PowerProfiles.degradationReason !== PerformanceDegradationReason.None
            text: {
                if (PowerProfiles.degradationReason === PerformanceDegradationReason.HighTemperature)
                    return "⚠ Performance limited: high temperature.";

                if (PowerProfiles.degradationReason === PerformanceDegradationReason.LapDetected)
                    return "⚠ Performance limited: lap mode detected.";

                return "";
            }
            color: Theme.accentAlert
            font.family: Theme.fontMono
            font.pixelSize: 10
        }

        Item {
            Layout.fillHeight: true
        }

    }

}
