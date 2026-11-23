import QtQuick
import QtQuick.Layouts
import ".."
import "."

// =============================================================================
// THEMING PAGE — palette grid, colour mode, matugen.
//
// The palette grid is built from the Themes catalog (config/themes/*.json), so
// the swatches shown here are always the colours that will actually be applied.
// =============================================================================
ColumnLayout {
    id: root

    spacing: 20

    SettingHeading {
        text: "CARTOGRAPHIC PALETTE PRESETS"
    }

    SettingNote {
        text: Themes.order.length > 0 ? ("Loaded from config/themes/ — " + Themes.order.length + " palettes, each with a light and a dark variant.") : "No palettes found in config/themes/. Check that index.json is present."
    }

    GridLayout {
        Layout.fillWidth: true
        columns: Math.max(1, Math.floor(root.width / 290))
        rowSpacing: 10
        columnSpacing: 10

        Repeater {
            model: Themes.list

            delegate: Rectangle {
                id: paletteCard

                required property var modelData

                readonly property bool isActive: Theme.activeThemeId === modelData.id

                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 0
                color: isActive ? Theme.accentBrass : (pMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: isActive ? 1.5 : 1

                MouseArea {
                    id: pMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.setTheme(paletteCard.modelData.id)
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Text {
                            Layout.fillWidth: true
                            text: paletteCard.modelData.name
                            color: paletteCard.isActive ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontTitle
                            font.pixelSize: 12
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        RowLayout {
                            spacing: 4

                            Repeater {
                                model: Themes.swatch(paletteCard.modelData.id, Theme.darkMode)

                                delegate: Rectangle {
                                    required property color modelData

                                    width: 11
                                    height: 11
                                    radius: 5.5
                                    color: modelData
                                    border.color: Theme.frameBorder
                                    border.width: 1
                                }

                            }

                        }

                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        text: paletteCard.modelData.description
                        color: paletteCard.isActive ? Theme.onAccentMuted : Theme.inkMuted
                        font.family: Theme.fontHandwritten
                        font.pixelSize: 12
                        wrapMode: Text.Wrap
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

    }

    SettingChoice {
        label: "COLOUR SCHEME"
        chipWidth: 170
        current: Theme.darkMode
        options: [{
            "value": false,
            "label": "󰖙 Day (Light)"
        }, {
            "value": true,
            "label": "󰖔 Night (Dark)"
        }]
        onPicked: function(value) {
            if (Theme.darkMode !== value)
                Theme.toggleDarkMode();

        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.frameBorder
        opacity: 0.4
    }

    SettingHeading {
        text: "MATUGEN DYNAMIC THEME ENGINE"
    }

    SettingNote {
        text: "Extract a palette from the active wallpaper. Requires matugen and the carto-apply-matugen helper to be installed."
    }

    SettingToggle {
        label: "Enable matugen theming"
        description: "When on, the wallpaper drives the palette instead of the preset above."
        checked: Theme.matugenEnabled
        onToggled: Theme.matugenEnabled = !Theme.matugenEnabled
    }

    SettingChoice {
        label: "SCHEME"
        chipWidth: 118
        current: Theme.matugenMode
        options: [{
            "value": "scheme-tonal-spot",
            "label": "Tonal Spot"
        }, {
            "value": "scheme-vibrant",
            "label": "Vibrant"
        }, {
            "value": "scheme-neutral",
            "label": "Neutral"
        }, {
            "value": "scheme-content",
            "label": "Content"
        }, {
            "value": "scheme-expressive",
            "label": "Expressive"
        }]
        onPicked: function(value) {
            Theme.matugenMode = value;
        }
    }

    Rectangle {
        Layout.preferredWidth: 260
        Layout.preferredHeight: 38
        radius: 0
        color: matugenBtnMouse.containsMouse ? Theme.accentBrass : Theme.paperBase
        border.color: Theme.frameBorder
        border.width: 1.5
        opacity: Theme.wallpaperPath !== "" ? 1 : 0.5

        RowLayout {
            anchors.centerIn: parent
            spacing: 8

            Text {
                text: "󰏘"
                color: matugenBtnMouse.containsMouse ? Theme.onAccent : Theme.inkPrimary
                font.family: Theme.fontMono
                font.pixelSize: 16
            }

            Text {
                text: "GENERATE FROM WALLPAPER"
                color: matugenBtnMouse.containsMouse ? Theme.onAccent : Theme.inkPrimary
                font.family: Theme.fontTitle
                font.pixelSize: 11
                font.bold: true
                font.letterSpacing: 1
            }

        }

        MouseArea {
            id: matugenBtnMouse

            anchors.fill: parent
            hoverEnabled: true
            enabled: Theme.wallpaperPath !== ""
            cursorShape: Qt.PointingHandCursor
            onClicked: Theme.runMatugen()
        }

    }

    SettingNote {
        text: "Select a wallpaper under Canvas & Wallpaper first."
        visible: Theme.wallpaperPath === ""
    }

}
