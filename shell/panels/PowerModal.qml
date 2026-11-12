import QtQuick
import QtQuick.Layouts
import Quickshell
import ".."
import "../widgets"

CartoCard {
    id: powerModal

    title: "Power Menu"
    subtitle: "Session Options"
    iconSymbol: "󰐥"

    ColumnLayout {
        anchors.fill: parent
        spacing: 16

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: "Choose an option:"
            color: Theme.inkSecondary
            font.family: Theme.fontDisplay
            font.pixelSize: 13
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 16

            // Lock
            ColumnLayout {
                spacing: 6
                TactileIcon {
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52
                    iconSize: 26
                    iconSymbol: "󰌾"
                    onClicked: {
                        Theme.closeDrawers();
                        Quickshell.execDetached(["loginctl", "lock-session"]);
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Lock"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            // Suspend
            ColumnLayout {
                spacing: 6
                TactileIcon {
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52
                    iconSize: 26
                    iconSymbol: "󰤄"
                    onClicked: {
                        Theme.closeDrawers();
                        Quickshell.execDetached(["systemctl", "suspend"]);
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Suspend"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            // Reboot
            ColumnLayout {
                spacing: 6
                TactileIcon {
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52
                    iconSize: 26
                    iconSymbol: "󰜉"
                    onClicked: {
                        Theme.closeDrawers();
                        Quickshell.execDetached(["systemctl", "reboot"]);
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Restart"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.bold: true
                }
            }

            // Poweroff
            ColumnLayout {
                spacing: 6
                TactileIcon {
                    Layout.preferredWidth: 52
                    Layout.preferredHeight: 52
                    iconSize: 26
                    iconSymbol: "󰐥"
                    onClicked: {
                        Theme.closeDrawers();
                        Quickshell.execDetached(["systemctl", "poweroff"]);
                    }
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    text: "Shut Down"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.bold: true
                }
            }
        }
    }
}
