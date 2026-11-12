import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import ".."
import "../widgets"

CartoCard {
    id: btPanel

    title: "Bluetooth"
    subtitle: "Connected Devices • hci0"
    iconSymbol: "󰂯"

    property var devices: [
        { name: "Airdopes 800 HiDef", type: "headset", battery: 80, connected: false },
        { name: "Airdopes 161", type: "headset", battery: 70, connected: false },
        { name: "Wireless Mouse", type: "mouse", battery: 90, connected: false }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: btPanel.devices
            spacing: 4

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: ListView.view.width
                height: 50
                radius: 0
                color: modelData.connected
                       ? Theme.accentBrass
                       : (btMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: btMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        console.log("Connect to BT device " + modelData.name);
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: modelData.type === "headset" ? "󰋋" : (modelData.type === "mouse" ? "󰍽" : "󰌌")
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
                            text: modelData.name
                            color: modelData.connected
                                   ? (Theme.darkMode ? "#191613" : "#261C14")
                                   : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: (modelData.connected ? "Connected" : "Paired") + (modelData.battery ? (" • " + modelData.battery + "%") : "")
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
