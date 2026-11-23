import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import ".."
import "../widgets"

// =============================================================================
// WI-FI DRAWER — live networks via the NetworkManager service.
//
// Everything here is real: no placeholder SSIDs, no nmcli text parsing (whose
// colon-separated output corrupts any SSID containing a colon).
// =============================================================================
CartoCard {
    id: wifiPanel

    // First Wi-Fi capable device NetworkManager reports.
    readonly property var wifiDevice: {
        var devices = Networking.devices ? Networking.devices.values : [];
        for (var i = 0; i < devices.length; i++) {
            if (devices[i] && devices[i].type === DeviceType.Wifi)
                return devices[i];

        }
        return null;
    }
    readonly property var networks: {
        if (!wifiDevice || !wifiDevice.networks)
            return [];

        var list = wifiDevice.networks.values.slice();
        // Connected first, then by signal strength.
        list.sort(function(a, b) {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;

            return (b.signalStrength || 0) - (a.signalStrength || 0);
        });
        return list;
    }
    readonly property bool scanning: wifiDevice ? wifiDevice.scannerEnabled : false

    // Called by GridDrawer each time the drawer opens, so the list is never
    // a stale snapshot from login.
    function drawerOpened() {
        rescan();
    }

    function rescan() {
        if (wifiDevice)
            wifiDevice.scannerEnabled = true;

    }

    function securityLabel(net) {
        if (!net)
            return "";

        switch (net.security) {
        case WifiSecurityType.Open:
            return "Open";
        case WifiSecurityType.Owe:
            return "Open (OWE)";
        case WifiSecurityType.StaticWep:
        case WifiSecurityType.DynamicWep:
            return "WEP";
        case WifiSecurityType.WpaPsk:
            return "WPA";
        case WifiSecurityType.Wpa2Psk:
            return "WPA2";
        case WifiSecurityType.Sae:
            return "WPA3";
        case WifiSecurityType.Wpa3SuiteB192:
            return "WPA3 Suite-B";
        case WifiSecurityType.WpaEap:
        case WifiSecurityType.Wpa2Eap:
        case WifiSecurityType.Leap:
            return "802.1X";
        default:
            return WifiSecurityType.toString(net.security);
        }
    }

    // A secured network with no saved profile needs a passphrase, which this
    // panel has no field for yet.
    function needsPassphrase(net) {
        return net && !net.known && net.security !== WifiSecurityType.Open && net.security !== WifiSecurityType.Owe;
    }

    function signalGlyph(strength) {
        if (strength > 75)
            return "󰤨";

        if (strength > 50)
            return "󰤥";

        if (strength > 25)
            return "󰤢";

        return "󰤟";
    }

    // Network awaiting a passphrase in the inline field, if any.
    property var pendingNetwork: null

    function submitPassphrase() {
        if (pendingNetwork && pskField.text.length > 0) {
            pendingNetwork.connectWithPsk(pskField.text);
            pendingNetwork = null;
            pskField.text = "";
        }
    }

    title: "Wi-Fi Networks"
    subtitle: wifiDevice ? ("Wireless LAN • " + wifiDevice.name) : "No wireless adapter"
    iconSymbol: "󰤨"
    // Keep scanning only while the panel is actually on screen.
    Component.onCompleted: rescan()
    Component.onDestruction: {
        if (wifiDevice)
            wifiDevice.scannerEnabled = false;

    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // --- Radio toggle & rescan -----------------------------------------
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
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: {
                        if (!Networking.wifiHardwareEnabled)
                            return "󰤮 Wi-Fi blocked by hardware switch";

                        return Networking.wifiEnabled ? "󰤨 Wi-Fi On" : "󰤭 Wi-Fi Off";
                    }
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.bold: true
                }

                Rectangle {
                    Layout.preferredWidth: 46
                    Layout.preferredHeight: 22
                    radius: 0
                    color: Networking.wifiEnabled ? Theme.accentBrass : "transparent"
                    border.color: Theme.frameBorder
                    border.width: 1
                    opacity: Networking.wifiHardwareEnabled ? 1 : 0.4

                    Text {
                        anchors.centerIn: parent
                        text: Networking.wifiEnabled ? "ON" : "OFF"
                        color: Networking.wifiEnabled ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: Networking.wifiHardwareEnabled
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
                    }

                }

                Rectangle {
                    Layout.preferredWidth: 54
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
                        onClicked: wifiPanel.rescan()
                    }

                }

            }

        }

        // --- Network list ---------------------------------------------------
        ListView {
            id: netList

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: wifiPanel.networks
            spacing: 4

            delegate: Rectangle {
                id: netRow

                required property var modelData

                readonly property bool isConnected: modelData && modelData.connected
                readonly property bool busy: modelData && modelData.stateChanging

                width: netList.width
                height: 50
                radius: 0
                color: isConnected ? Theme.accentBrass : (netMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: netMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (!netRow.modelData)
                            return ;

                        if (netRow.isConnected) {
                            netRow.modelData.disconnect();
                            return ;
                        }
                        if (wifiPanel.needsPassphrase(netRow.modelData)) {
                            // Ask inline rather than firing a connect that can
                            // only fail silently.
                            wifiPanel.pendingNetwork = netRow.modelData;
                            pskField.text = "";
                            pskField.forceActiveFocus();
                        } else {
                            // Saved profile, or an open network.
                            netRow.modelData.connect();
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: wifiPanel.signalGlyph(netRow.modelData ? netRow.modelData.signalStrength : 0)
                        color: netRow.isConnected ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: netRow.modelData ? (netRow.modelData.name || "(hidden network)") : ""
                            color: netRow.isConnected ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: {
                                if (!netRow.modelData)
                                    return "";

                                if (netRow.busy)
                                    return "Connecting…";

                                var bits = [];
                                if (netRow.isConnected)
                                    bits.push("Connected");
                                else if (netRow.modelData.known)
                                    bits.push("Saved");
                                bits.push(wifiPanel.securityLabel(netRow.modelData));
                                bits.push(Math.round(netRow.modelData.signalStrength) + "%");
                                return bits.join(" • ");
                            }
                            color: netRow.isConnected ? Theme.onAccentMuted : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }

                    }

                    Text {
                        text: netRow.isConnected ? "󰄬" : (netRow.modelData && netRow.modelData.known ? "󰁯" : "")
                        color: netRow.isConnected ? Theme.onAccent : Theme.inkMuted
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

            // Empty state
            Text {
                anchors.centerIn: parent
                width: parent.width - 24
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                visible: wifiPanel.networks.length === 0
                text: {
                    if (!wifiPanel.wifiDevice)
                        return "No wireless adapter found.";

                    if (!Networking.wifiEnabled)
                        return "Wi-Fi is switched off.";

                    return "Scanning for networks…";
                }
                color: Theme.inkMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 12
            }

        }

        // --- Inline passphrase prompt ---------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 34
            visible: wifiPanel.pendingNetwork !== null
            radius: 0
            color: Theme.paperBase
            border.color: Theme.accentBrass
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 8

                Text {
                    text: "󰌾"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 15
                }

                TextInput {
                    id: pskField

                    Layout.fillWidth: true
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 12
                    echoMode: TextInput.Password
                    clip: true
                    onAccepted: wifiPanel.submitPassphrase()
                    Keys.onEscapePressed: wifiPanel.pendingNetwork = null

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: wifiPanel.pendingNetwork ? ("Passphrase for " + wifiPanel.pendingNetwork.name) : ""
                        color: Theme.inkMuted
                        font.family: Theme.fontDisplay
                        font.italic: true
                        font.pixelSize: 12
                        visible: pskField.text === ""
                        elide: Text.ElideRight
                        width: parent.width
                    }

                }

                Rectangle {
                    Layout.preferredWidth: 54
                    Layout.preferredHeight: 22
                    radius: 0
                    color: pskField.text.length > 0 ? Theme.accentBrass : "transparent"
                    border.color: Theme.frameBorder
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "Join"
                        color: pskField.text.length > 0 ? Theme.onAccent : Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 11
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: pskField.text.length > 0
                        cursorShape: Qt.PointingHandCursor
                        onClicked: wifiPanel.submitPassphrase()
                    }

                }

            }

        }

    }

}
