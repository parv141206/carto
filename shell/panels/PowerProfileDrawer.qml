import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import ".."
import "../widgets"

CartoCard {
    id: powerProfilePanel

    title: "Power & Performance"
    subtitle: "Hardware Energy Profiles"
    iconSymbol: "󰾆"

    property string activeProfile: "balanced"

    Process {
        id: profileChecker
        command: ["powerprofilesctl", "get"]
        running: true
        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) {
                var trimmed = line.trim();
                if (trimmed.length > 0) {
                    powerProfilePanel.activeProfile = trimmed;
                }
            }
        }
    }

    function setProfile(profile) {
        powerProfilePanel.activeProfile = profile;
        Quickshell.execDetached(["powerprofilesctl", "set", profile]);
        if (profile === "power-saver") {
            Quickshell.execDetached(["hyprctl", "keyword", "monitor", "eDP-1,1920x1080@60.01,0x0,1"]);
        } else {
            Quickshell.execDetached(["hyprctl", "keyword", "monitor", "eDP-1,1920x1080@120.00,0x0,1"]);
        }
        profileChecker.running = true;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        Repeater {
            model: [
                { id: "performance", label: "Ultra Performance", desc: "Maximum CPU clock • 120Hz Smooth", icon: "󰓅" },
                { id: "balanced", label: "Balanced", desc: "Default dynamic scaling • 120Hz", icon: "󰾆" },
                { id: "power-saver", label: "Power Saver", desc: "Quiet & cool battery life • 60Hz", icon: "󰌪" }
            ]

            delegate: Rectangle {
                required property var modelData
                required property int index

                Layout.fillWidth: true
                Layout.preferredHeight: 56
                radius: 0

                readonly property bool isCurrent: powerProfilePanel.activeProfile === modelData.id

                color: isCurrent ? Theme.accentBrass : (optMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                Behavior on color { ColorAnimation { duration: 120 } }

                MouseArea {
                    id: optMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: powerProfilePanel.setProfile(modelData.id)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: modelData.icon
                        color: parent.parent.isCurrent
                               ? (Theme.darkMode ? "#191613" : "#261C14")
                               : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: modelData.label
                            color: parent.parent.parent.isCurrent
                                   ? (Theme.darkMode ? "#191613" : "#261C14")
                                   : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                        }

                        Text {
                            text: modelData.desc
                            color: parent.parent.parent.isCurrent
                                   ? (Theme.darkMode ? "#231F1A" : "#3C2E21")
                                   : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }
                    }

                    Text {
                        text: parent.parent.isCurrent ? "󰄬" : ""
                        color: Theme.darkMode ? "#191613" : "#261C14"
                        font.family: Theme.fontMono
                        font.pixelSize: 16
                        font.bold: true
                    }
                }
            }
        }
    }
}
