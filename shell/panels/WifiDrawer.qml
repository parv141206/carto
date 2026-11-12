import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import ".."
import "../widgets"

CartoCard {
    id: wifiPanel

    title: "Wi-Fi Networks"
    subtitle: "Wireless LAN • wlan0"
    iconSymbol: "󰤨"

    property var networkList: [
        { ssid: "HiFi", signal: 100, security: "WPA2", connected: true },
        { ssid: "Jiyu", signal: 82, security: "WPA2", connected: false },
        { ssid: "Mayara", signal: 62, security: "WPA2", connected: false },
        { ssid: "iBall-Baton", signal: 55, security: "WPA2", connected: false },
        { ssid: "VAIDEHI", signal: 54, security: "WPA2", connected: false }
    ]

    property var scannedItems: []

    Process {
        id: wifiScanner
        command: ["nmcli", "-t", "-f", "IN-USE,SSID,SIGNAL,SECURITY", "dev", "wifi"]
        running: false

        stdout: SplitParser {
            splitMarker: "\n"
            onRead: function(line) {
                var trimmed = line.trim();
                if (!trimmed) return;
                var parts = trimmed.split(":");
                if (parts.length >= 4) {
                    var inUse = parts[0].indexOf("*") !== -1;
                    var ssid = parts[1];
                    var sig = parseInt(parts[2]) || 50;
                    var sec = parts[3] || "WPA2";
                    if (ssid && ssid.length > 0) {
                        wifiPanel.scannedItems.push({
                            ssid: ssid,
                            signal: sig,
                            security: sec,
                            connected: inUse
                        });
                    }
                }
            }
        }

        onExited: function(exitCode, exitStatus) {
            if (wifiPanel.scannedItems.length > 0) {
                // Deduplicate by ssid
                var seen = {};
                var deduped = [];
                for (var i = 0; i < wifiPanel.scannedItems.length; i++) {
                    var item = wifiPanel.scannedItems[i];
                    if (!seen[item.ssid]) {
                        seen[item.ssid] = true;
                        deduped.push(item);
                    }
                }
                // Sort connected first, then by signal descending
                deduped.sort(function(a, b) {
                    if (a.connected && !b.connected) return -1;
                    if (!a.connected && b.connected) return 1;
                    return b.signal - a.signal;
                });
                wifiPanel.networkList = deduped;
            }
        }
    }

    Component.onCompleted: {
        wifiPanel.scannedItems = [];
        wifiScanner.running = true;
    }

    function refreshWifi() {
        wifiPanel.scannedItems = [];
        wifiScanner.running = true;
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // Quick Controls Bar (Sharp, Monochromatic)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8

                Text {
                    text: "󰤨 Wi-Fi Active"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    Layout.preferredWidth: 60
                    Layout.preferredHeight: 22
                    radius: 0
                    color: scanMouse.containsMouse ? Theme.selectionBg : "transparent"
                    border.color: Theme.frameBorder
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "Scan"
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                    }

                    MouseArea {
                        id: scanMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: wifiPanel.refreshWifi()
                    }
                }
            }
        }

        // Scrollable List of Available Networks (Sharp, Monochromatic)
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: wifiPanel.networkList
            spacing: 4

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: ListView.view.width
                height: 50
                radius: 0

                color: modelData.connected
                       ? Theme.accentBrass
                       : (netMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                Behavior on color { ColorAnimation { duration: 120 } }

                MouseArea {
                    id: netMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (!modelData.connected) {
                            Quickshell.execDetached(["nmcli", "dev", "wifi", "connect", modelData.ssid]);
                            wifiPanel.refreshWifi();
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: modelData.signal > 70 ? "󰤨" : (modelData.signal > 40 ? "󰤥" : "󰤢")
                        color: modelData.connected
                                ? (Theme.darkMode ? "#191613" : "#261C14")
                                : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: modelData.ssid
                            color: modelData.connected
                                   ? (Theme.darkMode ? "#191613" : "#261C14")
                                   : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: (modelData.connected ? "Connected • " : "") + modelData.security + " (" + modelData.signal + "%)"
                            color: modelData.connected
                                   ? (Theme.darkMode ? "#231F1A" : "#3C2E21")
                                   : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }
                    }

                    Text {
                        text: modelData.connected ? "󰄬" : ""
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
