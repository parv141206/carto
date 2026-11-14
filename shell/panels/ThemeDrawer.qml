import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import ".."
import "../widgets"

CartoCard {
    id: themePanel

    title: "Cartographic Themes"
    subtitle: "Palette Presets & Swatches"
    iconSymbol: "󰖔"

    readonly property var themes: [
        { id: "nautical", name: "Antique Nautical",
          swatchDark: ["#191613", "#201B16", "#E2D7C3", "#D8A243", "#44708E"],
          swatchLight: ["#F5EEDB", "#E4D6B0", "#261C14", "#C59235", "#2A4B63"] },
        { id: "blueprint", name: "Architectural Blueprint",
          swatchDark: ["#0F2132", "#162D42", "#E8EFF5", "#D4A359", "#4A8BB2"],
          swatchLight: ["#E6EFF6", "#D5E4F0", "#11263B", "#B8863A", "#2B587A"] },
        { id: "grimoire", name: "Alchemist Grimoire",
          swatchDark: ["#14110F", "#1D1815", "#E5DCD3", "#C99A45", "#8A3C38"],
          swatchLight: ["#F2E8DC", "#E2D3C0", "#221915", "#B5832E", "#7A2E2A"] },
        { id: "surveyor", name: "Topographic Surveyor",
          swatchDark: ["#141612", "#1D201A", "#DEE0D5", "#C89E48", "#4A6E52"],
          swatchLight: ["#F1EFE6", "#DFDDD0", "#20241B", "#B88E35", "#3D5E44"] },
        { id: "celestial", name: "Celestial Star Atlas",
          swatchDark: ["#0D111A", "#141A26", "#E2E8F0", "#E2B258", "#38BDF8"],
          swatchLight: ["#EDF2F7", "#DCE4EE", "#151C2C", "#C99532", "#0284C7"] },
        { id: "draftsman", name: "Patent Draftsman",
          swatchDark: ["#171411", "#1E1A16", "#E2D6C5", "#C69038", "#6D6357"],
          swatchLight: ["#EFE8DC", "#D8CDBA", "#291D13", "#B27D2C", "#4B443B"] },
        { id: "deep_ocean", name: "Deep Ocean Abyss",
          swatchDark: ["#03071E", "#071424", "#E0F2FE", "#FFB703", "#00F5D4"],
          swatchLight: ["#EDF4F9", "#CFE1EE", "#0C2340", "#C68A1B", "#0284C7"] },
        { id: "rose_pine", name: "Rosé Pine",
          swatchDark: ["#191724", "#211e30", "#e0def4", "#f6c177", "#ebbcba"],
          swatchLight: ["#faf4ed", "#f2e9de", "#575279", "#ea9d34", "#d7827e"] },
        { id: "tokyo_night", name: "Tokyo Night",
          swatchDark: ["#1a1b26", "#1f2335", "#c0caf5", "#e0af68", "#7aa2f7"],
          swatchLight: ["#e1e2e7", "#cbccd1", "#3760bf", "#8c6c3e", "#2e7de9"] },
        { id: "nordic_chart", name: "Nordic Hydrographic",
          swatchDark: ["#2e3440", "#353b49", "#eceff4", "#ebcb8b", "#88c0d0"],
          swatchLight: ["#eceff4", "#d8dee9", "#2e3440", "#d08770", "#5e81ac"] },
        { id: "charcoal", name: "Charcoal & Carbon",
          swatchDark: ["#0B0C0E", "#0E1012", "#E4E6EB", "#E5B85C", "#53738F"],
          swatchLight: ["#EAEBEE", "#D4D6DB", "#18191C", "#B38228", "#344B5E"] },
        { id: "amoled", name: "AMOLED Void",
          swatchDark: ["#000000", "#050506", "#FFFFFF", "#F59E0B", "#38BDF8"],
          swatchLight: ["#FFFFFF", "#EDEDF0", "#101012", "#B38228", "#2563EB"] }
    ]

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: themePanel.themes
            spacing: 5

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: ListView.view.width
                height: 42
                radius: 0
                color: (Theme.activeThemeId === modelData.id)
                       ? Theme.accentBrass
                       : (tMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: tMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.setTheme(modelData.id)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        text: modelData.name
                        color: (Theme.activeThemeId === modelData.id)
                               ? (Theme.darkMode ? "#191613" : "#261C14")
                               : Theme.inkPrimary
                        font.family: Theme.fontTitle
                        font.pixelSize: 11
                        font.bold: true
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                    }

                    // 5-Color Swatch Preview
                    RowLayout {
                        spacing: 3
                        Repeater {
                            model: Theme.darkMode ? modelData.swatchDark : modelData.swatchLight
                            delegate: Rectangle {
                                required property color modelData
                                width: 10
                                height: 10
                                radius: 5
                                color: modelData
                                border.color: Theme.frameBorder
                                border.width: 1
                            }
                        }
                    }
                }
            }
        }

        // Realtime Interactive World Map Toggle
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            color: mapToggleMouse.containsMouse ? Theme.selectionBg : (Theme.showWorldMap ? Theme.selectionBg : Theme.paperSecondary)
            border.color: Theme.showWorldMap ? Theme.accentBrass : Theme.frameBorder
            border.width: 1

            MouseArea {
                id: mapToggleMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Theme.showWorldMap = !Theme.showWorldMap
            }

            RowLayout {
                anchors.centerIn: parent
                spacing: 8

                Text {
                    text: Theme.showWorldMap ? "󰘳 Realtime World Map: ACTIVE" : "󰘳 Realtime World Map: OFF"
                    color: Theme.showWorldMap ? Theme.accentBrass : Theme.inkSecondary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }

        // Dark / Light Mode Toggle Button
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            color: dmMouse.containsMouse ? Theme.selectionBg : Theme.paperSecondary
            border.color: Theme.frameBorder
            border.width: 1

            MouseArea {
                id: dmMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Theme.toggleDarkMode()
            }

            RowLayout {
                anchors.centerIn: parent
                spacing: 8

                Text {
                    text: Theme.darkMode ? "󰖙 Switch to Light Mode" : "󰖔 Switch to Dark Mode"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 11
                    font.bold: true
                }
            }
        }
    }
}
