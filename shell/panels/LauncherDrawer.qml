import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import ".."
import "../widgets"

CartoCard {
    id: launcherPanel

    title: "Applications"
    subtitle: "Launchers & Quick Access"
    iconSymbol: "󰣇"

    property string filterText: ""

    property var appList: [
        { name: "Terminal (Kitty)", exec: "kitty", icon: "󰆍", desc: "GPU terminal emulator" },
        { name: "Terminal (Ghostty)", exec: "ghostty", icon: "󰆍", desc: "Ghostty terminal" },
        { name: "Web Browser", exec: "firefox", icon: "󰇧", desc: "Firefox browser" },
        { name: "Code Editor", exec: "code", icon: "󰨞", desc: "Visual Studio Code" },
        { name: "File Manager", exec: "nautilus", icon: "󰉋", desc: "Files and folders" },
        { name: "Text Editor", exec: "gedit", icon: "󰏫", desc: "Notes and documents" },
        { name: "System Monitor", exec: "btop", icon: "󰓅", desc: "System resource monitor" },
        { name: "Carto Settings", exec: "carto-settings", icon: "󰒓", desc: "Configure desktop environment" }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Search Input (Sharp Square, Monochromatic)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    text: "󰍉"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                }

                TextInput {
                    id: searchInput
                    Layout.fillWidth: true
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 13
                    focus: true
                    onTextChanged: launcherPanel.filterText = text.toLowerCase()

                    Text {
                        anchors.fill: parent
                        text: "Search applications..."
                        color: Theme.inkMuted
                        font.family: Theme.fontDisplay
                        font.italic: true
                        font.pixelSize: 13
                        visible: searchInput.text === ""
                    }
                }
            }
        }

        // App List (Sharp, Monochromatic)
        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: launcherPanel.appList
            spacing: 4

            delegate: Rectangle {
                required property var modelData
                required property int index

                visible: launcherPanel.filterText === "" || modelData.name.toLowerCase().indexOf(launcherPanel.filterText) !== -1

                width: ListView.view.width
                height: 50
                radius: 0
                color: appMouse.containsMouse ? Theme.selectionBg : Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: appMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        Theme.closeDrawers();
                        Quickshell.execDetached([modelData.exec]);
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    Text {
                        text: modelData.icon
                        color: Theme.inkPrimary
                        font.family: Theme.fontMono
                        font.pixelSize: 22
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: modelData.name
                            color: Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                        }

                        Text {
                            text: modelData.desc
                            color: Theme.inkMuted
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }
    }
}
