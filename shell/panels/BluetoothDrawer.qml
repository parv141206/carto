import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import ".."
import "../widgets"

// =============================================================================
// BLUETOOTH DRAWER — live devices via the BlueZ service.
// =============================================================================
CartoCard {
    id: btPanel

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: {
        if (!adapter || !adapter.devices)
            return [];

        var list = adapter.devices.values.slice();
        // Connected first, then paired, then by name.
        list.sort(function(a, b) {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;

            if (a.paired !== b.paired)
                return a.paired ? -1 : 1;

            return (a.name || "").localeCompare(b.name || "");
        });
        return list;
    }

    // Discovery is expensive; only run it while the drawer is open.
    function drawerOpened() {
        if (adapter && adapter.enabled)
            adapter.discovering = true;

    }

    function deviceGlyph(device) {
        var icon = device && device.icon ? device.icon : "";
        if (icon.indexOf("headset") !== -1 || icon.indexOf("headphone") !== -1 || icon.indexOf("audio") !== -1)
            return "󰋋";

        if (icon.indexOf("mouse") !== -1)
            return "󰍽";

        if (icon.indexOf("keyboard") !== -1)
            return "󰌌";

        if (icon.indexOf("phone") !== -1)
            return "󰄜";

        if (icon.indexOf("computer") !== -1)
            return "󰟀";

        if (icon.indexOf("watch") !== -1)
            return "󰖉";

        return "󰂯";
    }

    function statusLine(device) {
        if (!device)
            return "";

        if (device.pairing)
            return "Pairing…";

        var bits = [];
        bits.push(device.connected ? "Connected" : (device.paired || device.bonded ? "Paired" : "Available"));
        if (device.connected && device.batteryAvailable)
            bits.push(Math.round(device.battery <= 1 ? device.battery * 100 : device.battery) + "%");

        return bits.join(" • ");
    }

    title: "Bluetooth"
    subtitle: adapter ? ("Devices • " + adapter.adapterId) : "No adapter"
    iconSymbol: "󰂯"
    Component.onCompleted: drawerOpened()
    Component.onDestruction: {
        if (adapter)
            adapter.discovering = false;

    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // --- Adapter power & discovery -------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1
            visible: btPanel.adapter !== null

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: {
                        if (!btPanel.adapter)
                            return "";

                        if (!btPanel.adapter.enabled)
                            return "󰂲 Bluetooth Off";

                        return btPanel.adapter.discovering ? "󰂯 Scanning…" : "󰂯 Bluetooth On";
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
                    color: (btPanel.adapter && btPanel.adapter.enabled) ? Theme.accentBrass : "transparent"
                    border.color: Theme.frameBorder
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: (btPanel.adapter && btPanel.adapter.enabled) ? "ON" : "OFF"
                        color: (btPanel.adapter && btPanel.adapter.enabled) ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (btPanel.adapter)
                                btPanel.adapter.enabled = !btPanel.adapter.enabled;

                        }
                    }

                }

                Rectangle {
                    Layout.preferredWidth: 54
                    Layout.preferredHeight: 22
                    radius: 0
                    color: scanMouse.containsMouse ? Theme.selectionBg : "transparent"
                    border.color: Theme.frameBorder
                    border.width: 1
                    opacity: (btPanel.adapter && btPanel.adapter.enabled) ? 1 : 0.4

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
                        enabled: btPanel.adapter !== null && btPanel.adapter.enabled
                        cursorShape: Qt.PointingHandCursor
                        onClicked: btPanel.adapter.discovering = !btPanel.adapter.discovering
                    }

                }

            }

        }

        // --- Device list ----------------------------------------------------
        ListView {
            id: deviceList

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: btPanel.devices
            spacing: 4

            delegate: Rectangle {
                id: btRow

                required property var modelData

                readonly property bool isConnected: modelData && modelData.connected

                width: deviceList.width
                height: 50
                radius: 0
                color: isConnected ? Theme.accentBrass : (btMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: btMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                        if (!btRow.modelData)
                            return ;

                        if (mouse.button === Qt.RightButton) {
                            // Right click forgets a paired device.
                            if (btRow.modelData.paired || btRow.modelData.bonded)
                                btRow.modelData.forget();

                            return ;
                        }
                        if (btRow.isConnected)
                            btRow.modelData.disconnect();
                        else if (btRow.modelData.paired || btRow.modelData.bonded)
                            btRow.modelData.connect();
                        else
                            btRow.modelData.pair();
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: btPanel.deviceGlyph(btRow.modelData)
                        color: btRow.isConnected ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: btRow.modelData ? (btRow.modelData.name || btRow.modelData.deviceName || btRow.modelData.address) : ""
                            color: btRow.isConnected ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: btPanel.statusLine(btRow.modelData)
                            color: btRow.isConnected ? Theme.onAccentMuted : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }

                    }

                    Text {
                        text: btRow.isConnected ? "󰄬" : ""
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

            // Empty state
            Text {
                anchors.centerIn: parent
                width: parent.width - 24
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                visible: btPanel.devices.length === 0
                text: {
                    if (!btPanel.adapter)
                        return "No Bluetooth adapter found.";

                    if (!btPanel.adapter.enabled)
                        return "Bluetooth is switched off.";

                    return "No devices yet — press Scan.";
                }
                color: Theme.inkMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 12
            }

        }

        Text {
            Layout.fillWidth: true
            text: "Click to connect • right click to forget"
            color: Theme.inkMuted
            font.family: Theme.fontMono
            font.pixelSize: 9
            horizontalAlignment: Text.AlignHCenter
            visible: btPanel.devices.length > 0
        }

    }

}
