import "../widgets"
import ".."
import Qt.labs.folderlistmodel
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// =============================================================================
// SETTINGS MODAL — master configuration surface.
//
// Each category is a separate page inside a StackLayout. The previous version
// stacked all five pages as siblings inside one ScrollView and toggled their
// `visible` flag, which left the ScrollView unable to compute a content height
// and broke scrolling on the longer pages.
// =============================================================================
Rectangle {
    id: settingsRoot

    readonly property var categories: [{
        "icon": "󰔎",
        "title": "Palettes & Theming"
    }, {
        "icon": "󰆥",
        "title": "Geometry & Rulers"
    }, {
        "icon": "󰏫",
        "title": "Typography & Script"
    }, {
        "icon": "󰾆",
        "title": "Hardware & Display"
    }, {
        "icon": "󰋩",
        "title": "Canvas & Wallpaper"
    }]

    property int activeCategory: 0

    radius: 0
    color: Theme.paperSecondary
    border.color: Theme.frameBorder
    border.width: 1

    Image {
        anchors.fill: parent
        source: Theme.texturePath
        fillMode: Image.Tile
        opacity: Math.max(0, Math.min(0.35, Theme.textureRoughness * 0.4))
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ================= HEADER ==========================================
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                spacing: 12

                Text {
                    text: "󰒓"
                    color: Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 22
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2

                    Text {
                        text: "CARTO SETTINGS"
                        color: Theme.inkPrimary
                        font.family: Theme.fontTitle
                        font.pixelSize: 16
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    Text {
                        text: "Desktop Environment Configuration"
                        color: Theme.inkMuted
                        font.family: Theme.fontDisplay
                        font.pixelSize: 12
                    }

                }

                Rectangle {
                    width: 32
                    height: 32
                    radius: 0
                    color: closeMouse.containsMouse ? Theme.selectionBg : "transparent"
                    border.color: Theme.frameBorder
                    border.width: 1

                    Text {
                        anchors.centerIn: parent
                        text: "✕"
                        color: Theme.inkPrimary
                        font.pixelSize: 16
                        font.bold: true
                    }

                    MouseArea {
                        id: closeMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Theme.closeDrawers()
                    }

                }

            }

        }

        // ================= SIDEBAR + PAGES =================================
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // --- Sidebar ---
            Rectangle {
                Layout.preferredWidth: 240
                Layout.fillHeight: true
                radius: 0
                color: Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1

                ColumnLayout {
                    anchors.fill: parent
                    anchors.topMargin: 16
                    anchors.bottomMargin: 16
                    spacing: 4

                    Repeater {
                        model: settingsRoot.categories

                        delegate: Rectangle {
                            id: tabRow

                            required property var modelData
                            required property int index

                            readonly property bool isSelected: settingsRoot.activeCategory === index

                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            radius: 0
                            color: isSelected ? Theme.accentBrass : (tabMouse.containsMouse ? Theme.selectionBg : "transparent")
                            border.color: isSelected ? Theme.frameBorder : "transparent"
                            border.width: 1

                            MouseArea {
                                id: tabMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: settingsRoot.activeCategory = tabRow.index
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 16
                                spacing: 12

                                Text {
                                    text: tabRow.modelData.icon
                                    color: tabRow.isSelected ? Theme.onAccent : Theme.inkPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 18
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: tabRow.modelData.title
                                    color: tabRow.isSelected ? Theme.onAccent : Theme.inkPrimary
                                    font.family: Theme.fontTitle
                                    font.pixelSize: 12
                                    font.bold: tabRow.isSelected
                                    elide: Text.ElideRight
                                }

                            }

                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }

                            }

                        }

                    }

                    Item {
                        Layout.fillHeight: true
                    }

                    // Config file location, so it is discoverable.
                    Text {
                        Layout.fillWidth: true
                        Layout.leftMargin: 16
                        Layout.rightMargin: 16
                        text: "config.json\n~/.config/carto/"
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        wrapMode: Text.Wrap
                    }

                }

            }

            // --- Pages ---
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 0
                color: Theme.paperSecondary
                clip: true

                StackLayout {
                    anchors.fill: parent
                    currentIndex: settingsRoot.activeCategory

                    SettingsPage {
                        ThemingPage {
                        }

                    }

                    SettingsPage {
                        GeometryPage {
                        }

                    }

                    SettingsPage {
                        TypographyPage {
                        }

                    }

                    SettingsPage {
                        HardwarePage {
                        }

                    }

                    SettingsPage {
                        CanvasPage {
                        }

                    }

                }

            }

        }

    }

}
