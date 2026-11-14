import ".."
import "../widgets"
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: fullSettingsRoot

    property int activeCategory: 0 // 0: Themes, 1: Geometry, 2: Typography, 3: Hardware, 4: Wallpapers

    radius: 0
    color: Theme.paperSecondary
    border.color: Theme.frameBorder
    border.width: 1

    // Parchment texture overlay
    Image {
        anchors.fill: parent
        source: Theme.texturePath
        fillMode: Image.Tile
        opacity: 0.2
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // ================= TOP HEADER BAR =================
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

                // Close Button (Sharp Square)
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

        // ================= MAIN BODY: SIDEBAR + CONTENT =================
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            // 1. LEFT SIDEBAR (Category Navigation)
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
                        model: [{
                            "idx": 0,
                            "icon": "󰔎",
                            "title": "Palettes & Theming"
                        }, {
                            "idx": 1,
                            "icon": "󰆥",
                            "title": "Geometry & Rulers"
                        }, {
                            "idx": 2,
                            "icon": "󰏫",
                            "title": "Typography & Script"
                        }, {
                            "idx": 3,
                            "icon": "󰾆",
                            "title": "Hardware & Refresh"
                        }, {
                            "idx": 4,
                            "icon": "󰋩",
                            "title": "Textures & Canvas"
                        }]

                        delegate: Rectangle {
                            required property var modelData
                            readonly property bool isSelected: fullSettingsRoot.activeCategory === modelData.idx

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
                                onClicked: fullSettingsRoot.activeCategory = modelData.idx
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 16
                                anchors.rightMargin: 16
                                spacing: 12

                                Text {
                                    text: modelData.icon
                                    color: parent.parent.isSelected ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 18
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: modelData.title
                                    color: parent.parent.isSelected ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                    font.family: Theme.fontTitle
                                    font.pixelSize: 12
                                    font.bold: parent.parent.isSelected
                                }

                            }

                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }

                            }

                        }

                    }

                    // Spacer
                    Item {
                        Layout.fillHeight: true
                    }

                }

            }

            // 2. RIGHT CONTENT PANEL
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 0
                color: Theme.paperSecondary
                clip: true

                ScrollView {
                    anchors.fill: parent
                    anchors.margins: 28
                    contentWidth: availableWidth

                    // Category 0: Palettes & Theming
                    ColumnLayout {
                        width: parent.width
                        spacing: 20
                        visible: fullSettingsRoot.activeCategory === 0

                        Text {
                            text: "CARTOGRAPHIC PALETTE PRESETS"
                            color: Theme.inkPrimary
                            font.family: Theme.fontTitle
                            font.pixelSize: 15
                            font.bold: true
                        }

                        GridLayout {
                            Layout.fillWidth: true
                            columns: 3
                            rowSpacing: 10
                            columnSpacing: 10

                            Repeater {
                                model: [{
                                    "id": "nautical",
                                    "name": "Antique Nautical",
                                    "desc": "Aged ivory parchment, iron gall sepia ink, brass astrolabes",
                                    "swatchDark": ["#191613", "#201B16", "#E2D7C3", "#D8A243", "#44708E"],
                                    "swatchLight": ["#F5EEDB", "#E4D6B0", "#261C14", "#C59235", "#2A4B63"]
                                }, {
                                    "id": "blueprint",
                                    "name": "Architectural Blueprint",
                                    "desc": "Authentic Prussian blue drafting linen, chalk bone ink",
                                    "swatchDark": ["#0F2132", "#162D42", "#E8EFF5", "#D4A359", "#4A8BB2"],
                                    "swatchLight": ["#E6EFF6", "#D5E4F0", "#11263B", "#B8863A", "#2B587A"]
                                }, {
                                    "id": "grimoire",
                                    "name": "Alchemist Grimoire",
                                    "desc": "Scorched calfskin folio, raw soot ink & gold leaf",
                                    "swatchDark": ["#14110F", "#1D1815", "#E5DCD3", "#C99A45", "#8A3C38"],
                                    "swatchLight": ["#F2E8DC", "#E2D3C0", "#221915", "#B5832E", "#7A2E2A"]
                                }, {
                                    "id": "surveyor",
                                    "name": "Topographic Surveyor",
                                    "desc": "Field-book vellum, contour elevation sepia & transit brass",
                                    "swatchDark": ["#141612", "#1D201A", "#DEE0D5", "#C89E48", "#4A6E52"],
                                    "swatchLight": ["#F1EFE6", "#DFDDD0", "#20241B", "#B88E35", "#3D5E44"]
                                }, {
                                    "id": "celestial",
                                    "name": "Celestial Star Atlas",
                                    "desc": "Astral midnight velvet, starlight chalk rulings, gilded brass",
                                    "swatchDark": ["#0D111A", "#141A26", "#E2E8F0", "#E2B258", "#38BDF8"],
                                    "swatchLight": ["#EDF2F7", "#DCE4EE", "#151C2C", "#C99532", "#0284C7"]
                                }, {
                                    "id": "draftsman",
                                    "name": "Patent Draftsman",
                                    "desc": "Technical drawing linen, walnut ruling ink, mechanical bronze",
                                    "swatchDark": ["#171411", "#1E1A16", "#E2D6C5", "#C69038", "#6D6357"],
                                    "swatchLight": ["#EFE8DC", "#D8CDBA", "#291D13", "#B27D2C", "#4B443B"]
                                }, {
                                    "id": "deep_ocean",
                                    "name": "Deep Ocean Abyss",
                                    "desc": "Trench black, hydrothermal gold, bioluminescent cyan rulings",
                                    "swatchDark": ["#03071E", "#071424", "#E0F2FE", "#FFB703", "#00F5D4"],
                                    "swatchLight": ["#EDF4F9", "#CFE1EE", "#0C2340", "#C68A1B", "#0284C7"]
                                }, {
                                    "id": "rose_pine",
                                    "name": "Rosé Pine",
                                    "desc": "All natural pine, foam teal, love crimson, warm gold & rose",
                                    "swatchDark": ["#191724", "#211e30", "#e0def4", "#f6c177", "#ebbcba"],
                                    "swatchLight": ["#faf4ed", "#f2e9de", "#575279", "#ea9d34", "#d7827e"]
                                }, {
                                    "id": "tokyo_night",
                                    "name": "Tokyo Night",
                                    "desc": "Night drafting table, neon cyan rulings & warm lantern gold",
                                    "swatchDark": ["#1a1b26", "#1f2335", "#c0caf5", "#e0af68", "#7aa2f7"],
                                    "swatchLight": ["#e1e2e7", "#cbccd1", "#3760bf", "#8c6c3e", "#2e7de9"]
                                }, {
                                    "id": "nordic_chart",
                                    "name": "Nordic Hydrographic",
                                    "desc": "Arctic sea chart, snow storm linen, glacier frost & aurora gold",
                                    "swatchDark": ["#2e3440", "#353b49", "#eceff4", "#ebcb8b", "#88c0d0"],
                                    "swatchLight": ["#eceff4", "#d8dee9", "#2e3440", "#d08770", "#5e81ac"]
                                }, {
                                    "id": "charcoal",
                                    "name": "Charcoal & Carbon",
                                    "desc": "Deep obsidian graphite & dark charcoal paper, bone chalk rulings & burnished brass",
                                    "swatchDark": ["#0B0C0E", "#0E1012", "#E4E6EB", "#E5B85C", "#53738F"],
                                    "swatchLight": ["#EAEBEE", "#D4D6DB", "#18191C", "#B38228", "#344B5E"]
                                }, {
                                    "id": "amoled",
                                    "name": "AMOLED Void",
                                    "desc": "Pure pitch-black AMOLED table, starlight white ink & vibrant precision accents",
                                    "swatchDark": ["#000000", "#050506", "#FFFFFF", "#F59E0B", "#38BDF8"],
                                    "swatchLight": ["#FFFFFF", "#EDEDF0", "#101012", "#B38228", "#2563EB"]
                                }]

                                delegate: Rectangle {
                                    required property var modelData

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 104
                                    radius: 0
                                    color: (Theme.activeThemeId === modelData.id) ? Theme.accentBrass : (pMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                                    border.color: Theme.frameBorder
                                    border.width: 1

                                    MouseArea {
                                        id: pMouse

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: Theme.setTheme(modelData.id)
                                    }

                                    ColumnLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 4

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 6

                                            Text {
                                                text: modelData.name
                                                color: (Theme.activeThemeId === modelData.id) ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                                font.family: Theme.fontTitle
                                                font.pixelSize: 12
                                                font.bold: true
                                            }

                                            Item {
                                                Layout.fillWidth: true
                                            }

                                            // Swatch Preview Dots
                                            RowLayout {
                                                spacing: 4

                                                Repeater {
                                                    model: Theme.darkMode ? modelData.swatchDark : modelData.swatchLight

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
                                            text: modelData.desc
                                            color: (Theme.activeThemeId === modelData.id) ? (Theme.darkMode ? "#231F1A" : "#3C2E21") : Theme.inkMuted
                                            font.family: Theme.fontHandwritten
                                            font.pixelSize: 12
                                            wrapMode: Text.Wrap
                                        }

                                    }

                                }

                            }

                        }

                        // Color Mode (Light vs Dark)
                        ColumnLayout {
                            spacing: 8

                            Text {
                                text: "COLOR SCHEME (LIGHT / DARK)"
                                color: Theme.inkPrimary
                                font.family: Theme.fontTitle
                                font.pixelSize: 13
                                font.bold: true
                            }

                            RowLayout {
                                spacing: 14

                                Rectangle {
                                    Layout.preferredWidth: 160
                                    Layout.preferredHeight: 40
                                    radius: 0
                                    color: !Theme.darkMode ? Theme.accentBrass : Theme.paperBase
                                    border.color: Theme.frameBorder
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰖙 Warm Ivory (Day)"
                                        color: !Theme.darkMode ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                        font.family: Theme.fontTitle
                                        font.pixelSize: 12
                                        font.bold: !Theme.darkMode
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (Theme.darkMode) {
                                                Theme.toggleDarkMode();
                                            }
                                        }
                                    }

                                }

                                Rectangle {
                                    Layout.preferredWidth: 160
                                    Layout.preferredHeight: 40
                                    radius: 0
                                    color: Theme.darkMode ? Theme.accentBrass : Theme.paperBase
                                    border.color: Theme.frameBorder
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰖔 Dark Vellum (Night)"
                                        color: Theme.darkMode ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                        font.family: Theme.fontTitle
                                        font.pixelSize: 12
                                        font.bold: Theme.darkMode
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (!Theme.darkMode) {
                                                Theme.toggleDarkMode();
                                            }
                                        }
                                    }

                                }

                            }

                        }

                        // Matugen Dynamic Theme Engine
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            Text {
                                text: "MATUGEN DYNAMIC THEME ENGINE"
                                color: Theme.inkPrimary
                                font.family: Theme.fontTitle
                                font.pixelSize: 13
                                font.bold: true
                            }

                            Text {
                                text: "Extract harmonious cartographic color palettes from your active wallpaper in real time."
                                color: Theme.inkMuted
                                font.family: Theme.fontDisplay
                                font.pixelSize: 11
                            }

                            RowLayout {
                                spacing: 10

                                Repeater {
                                    model: [{
                                        "id": "scheme-tonal-spot",
                                        "name": "Tonal Spot"
                                    }, {
                                        "id": "scheme-vibrant",
                                        "name": "Vibrant"
                                    }, {
                                        "id": "scheme-neutral",
                                        "name": "Neutral"
                                    }, {
                                        "id": "scheme-content",
                                        "name": "Content"
                                    }, {
                                        "id": "scheme-expressive",
                                        "name": "Expressive"
                                    }]

                                    delegate: Rectangle {
                                        required property var modelData

                                        Layout.preferredWidth: 110
                                        Layout.preferredHeight: 32
                                        radius: 0
                                        color: (Theme.matugenMode === modelData.id) ? Theme.accentBrass : Theme.paperBase
                                        border.color: Theme.frameBorder
                                        border.width: 1

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.name
                                            color: (Theme.matugenMode === modelData.id) ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                            font.family: Theme.fontTitle
                                            font.pixelSize: 11
                                            font.bold: Theme.matugenMode === modelData.id
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: Theme.matugenMode = modelData.id
                                        }

                                    }

                                }

                            }

                            Rectangle {
                                Layout.preferredWidth: 260
                                Layout.preferredHeight: 38
                                radius: 0
                                color: matugenBtnMouse.containsMouse ? Theme.accentBrass : Theme.paperBase
                                border.color: Theme.frameBorder
                                border.width: 1.5

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 8

                                    Text {
                                        text: "󰏘"
                                        color: Theme.inkPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 16
                                    }

                                    Text {
                                        text: "GENERATE FROM WALLPAPER"
                                        color: Theme.inkPrimary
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
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Theme.runMatugen()
                                }

                            }

                        }

                    }

                    // Category 1: Geometry & Rulers
                    ColumnLayout {
                        width: parent.width
                        spacing: 20
                        visible: fullSettingsRoot.activeCategory === 1

                        Text {
                            text: "FRAME GEOMETRY & DRAFTING RULERS"
                            color: Theme.inkPrimary
                            font.family: Theme.fontTitle
                            font.pixelSize: 15
                            font.bold: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 16

                            Text {
                                text: "Outer Frame Thickness (x): " + Theme.frameThickness + "px"
                                color: Theme.inkPrimary
                                font.family: Theme.fontTitle
                                font.pixelSize: 13
                            }

                            Slider {
                                Layout.fillWidth: true
                                from: 32
                                to: 56
                                stepSize: 2
                                value: Theme.frameThickness
                                onMoved: Theme.frameThickness = Math.round(value)
                            }

                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 16

                            Text {
                                text: "Drafting Grid Opacity: " + Math.round(Theme.gridLineOpacity * 100) + "%"
                                color: Theme.inkPrimary
                                font.family: Theme.fontTitle
                                font.pixelSize: 13
                            }

                            Slider {
                                Layout.fillWidth: true
                                from: 0.05
                                to: 0.4
                                stepSize: 0.02
                                value: Theme.gridLineOpacity
                                onMoved: Theme.gridLineOpacity = value
                            }

                        }

                    }

                    // Category 2: Typography & Script
                    ColumnLayout {
                        width: parent.width
                        spacing: 20
                        visible: fullSettingsRoot.activeCategory === 2

                        Text {
                            text: "ACTIVE TYPOGRAPHY SUITE"
                            color: Theme.inkPrimary
                            font.family: Theme.fontTitle
                            font.pixelSize: 15
                            font.bold: true
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 80
                            radius: 0
                            color: Theme.paperBase
                            border.color: Theme.frameBorder
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Text {
                                    text: "1. Big Texts & Headers (Blackletter):"
                                    color: Theme.inkMuted
                                    font.family: Theme.fontTitle
                                    font.pixelSize: 11
                                }

                                Text {
                                    text: "UnifrakturMaguntia — Ancient Script"
                                    color: Theme.inkPrimary
                                    font.family: Theme.fontBlackletter
                                    font.pixelSize: 24
                                }

                            }

                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 80
                            radius: 0
                            color: Theme.paperBase
                            border.color: Theme.frameBorder
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Text {
                                    text: "2. Titles & Badges (Classical Serif):"
                                    color: Theme.inkMuted
                                    font.family: Theme.fontTitle
                                    font.pixelSize: 11
                                }

                                Text {
                                    text: "Cinzel — Classical Inscriptions"
                                    color: Theme.inkPrimary
                                    font.family: Theme.fontTitle
                                    font.pixelSize: 18
                                    font.bold: true
                                }

                            }

                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 80
                            radius: 0
                            color: Theme.paperBase
                            border.color: Theme.frameBorder
                            border.width: 1

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 4

                                Text {
                                    text: "3. Handwritten / Script Font:"
                                    color: Theme.inkMuted
                                    font.family: Theme.fontTitle
                                    font.pixelSize: 11
                                }

                                Text {
                                    text: "Indie Flower — Handwritten Script"
                                    color: Theme.inkPrimary
                                    font.family: Theme.fontHandwritten
                                    font.pixelSize: 18
                                }

                            }

                        }

                    }

                    // Category 3: Hardware & Refresh
                    ColumnLayout {
                        width: parent.width
                        spacing: 20
                        visible: fullSettingsRoot.activeCategory === 3

                        Text {
                            text: "DISPLAY REFRESH & GPU PROFILES"
                            color: Theme.inkPrimary
                            font.family: Theme.fontTitle
                            font.pixelSize: 15
                            font.bold: true
                        }

                        RowLayout {
                            spacing: 16

                            Rectangle {
                                Layout.preferredWidth: 160
                                Layout.preferredHeight: 44
                                radius: 0
                                color: Theme.accentBrass
                                border.color: Theme.frameBorder
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰾆 120 Hz Native"
                                    color: Theme.darkMode ? "#191613" : "#261C14"
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                            }

                            Rectangle {
                                Layout.preferredWidth: 160
                                Layout.preferredHeight: 44
                                radius: 0
                                color: Theme.paperBase
                                border.color: Theme.frameBorder
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰾅 60 Hz Saver"
                                    color: Theme.inkPrimary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 12
                                }

                            }

                        }

                        Text {
                            text: "GPU Status: Intel Raptor Lake-S UHD (i915) Active • NVIDIA RTX 3050 in Prime Offload"
                            color: Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 11
                        }

                    }

                    // Category 4: Wallpapers & Canvas
                    ColumnLayout {
                        width: parent.width
                        spacing: 16
                        visible: fullSettingsRoot.activeCategory === 4

                        Text {
                            text: "DESKTOP WALLPAPER & CANVAS ENGINE"
                            color: Theme.inkPrimary
                            font.family: Theme.fontTitle
                            font.pixelSize: 15
                            font.bold: true
                        }

                        // ================= 1. Realtime Vector World Map Toggle Card =================
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 68
                            color: Theme.showWorldMap ? (Theme.darkMode ? "#251e16" : "#ebe0c5") : (Theme.darkMode ? "#1d1915" : "#e6d7b5")
                            border.color: Theme.showWorldMap ? Theme.accentBrass : Theme.frameBorder
                            border.width: Theme.showWorldMap ? 1.5 : 1

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    Theme.showWorldMap = !Theme.showWorldMap;
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 14

                                // Icon Box
                                Rectangle {
                                    Layout.preferredWidth: 44
                                    Layout.preferredHeight: 44
                                    radius: 3
                                    color: Theme.showWorldMap ? Theme.accentBrass : (Theme.darkMode ? "#29231c" : "#dfceaa")
                                    border.color: Theme.frameBorder
                                    border.width: 1

                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰆊"
                                        color: Theme.showWorldMap ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkMuted
                                        font.family: Theme.fontMono
                                        font.pixelSize: 22
                                    }

                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 3

                                    RowLayout {
                                        spacing: 8

                                        Text {
                                            text: "REAL-TIME VECTOR WORLD MAP"
                                            color: Theme.inkPrimary
                                            font.family: Theme.fontTitle
                                            font.pixelSize: 13
                                            font.bold: true
                                        }

                                        Rectangle {
                                            height: 16
                                            implicitWidth: mapStatusTxt.implicitWidth + 10
                                            radius: 2
                                            color: Theme.showWorldMap ? (Theme.darkMode ? "#263820" : "#d2ecd0") : (Theme.darkMode ? "#332c25" : "#ded4be")
                                            border.color: Theme.showWorldMap ? Theme.accentSuccess : Theme.frameBorder
                                            border.width: 1

                                            Text {
                                                id: mapStatusTxt

                                                anchors.centerIn: parent
                                                text: Theme.showWorldMap ? "ACTIVE" : "OFF"
                                                color: Theme.showWorldMap ? Theme.accentSuccess : Theme.inkMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: 9
                                                font.bold: true
                                            }

                                        }

                                    }

                                    Text {
                                        text: Theme.showWorldMap ? "Interactive Conformal Miller Map with day/night solar terminator & hover telemetry." : "Turned OFF. Displaying normal wallpaper / drafting chart canvas."
                                        color: Theme.inkMuted
                                        font.family: Theme.fontDisplay
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                    }

                                }

                                // Interactive Pill Switch
                                Rectangle {
                                    Layout.preferredWidth: 46
                                    Layout.preferredHeight: 24
                                    radius: 12
                                    color: Theme.showWorldMap ? Theme.accentBrass : (Theme.darkMode ? "#362F27" : "#DCCBA2")
                                    border.color: Theme.frameBorder
                                    border.width: 1

                                    Rectangle {
                                        width: 18
                                        height: 18
                                        radius: 9
                                        anchors.verticalCenter: parent.verticalCenter
                                        x: Theme.showWorldMap ? parent.width - width - 3 : 3
                                        color: Theme.showWorldMap ? (Theme.darkMode ? "#191613" : "#F5EEDB") : Theme.inkMuted

                                        Behavior on x {
                                            NumberAnimation {
                                                duration: 180
                                                easing.type: Easing.OutCubic
                                            }

                                        }

                                    }

                                }

                            }

                        }

                        // ================= 2. Standard Wallpaper Gallery =================
                        Text {
                            text: "Select a normal background picture to blend beneath the Carto mathematical grid:"
                            color: Theme.inkMuted
                            font.family: Theme.fontDisplay
                            font.pixelSize: 12
                            Layout.topMargin: 4
                        }

                        // Wallpaper Grid (2 columns x 4 rows)
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: 10
                            columnSpacing: 12

                            Repeater {
                                model: [{
                                    "name": "Drafting Canvas (Default)",
                                    "path": "",
                                    "thumb": ""
                                }, {
                                    "name": "Dark Storm Over Seas",
                                    "path": "/home/parv/Pictures/Wallpapers/paintings/Dark Storm Over Choppy Seas.png",
                                    "thumb": "/home/parv/Pictures/Wallpapers/paintings/Dark Storm Over Choppy Seas.png"
                                }, {
                                    "name": "Vintage World Chart",
                                    "path": "/home/parv/Pictures/Wallpapers/maps_wp3294030-vintage-world-map-4k-wallpapers.jpg",
                                    "thumb": "/home/parv/Pictures/Wallpapers/maps_wp3294030-vintage-world-map-4k-wallpapers.jpg"
                                }, {
                                    "name": "Garden Painting",
                                    "path": "/home/parv/Pictures/Wallpapers/paintings/a_painting_of_a_garden_with_a_house_and_trees.jpeg",
                                    "thumb": "/home/parv/Pictures/Wallpapers/paintings/a_painting_of_a_garden_with_a_house_and_trees.jpeg"
                                }, {
                                    "name": "Tree & Water Canvas",
                                    "path": "/home/parv/Pictures/Wallpapers/paintings/a_painting_of_a_tree_and_water.jpg",
                                    "thumb": "/home/parv/Pictures/Wallpapers/paintings/a_painting_of_a_tree_and_water.jpg"
                                }, {
                                    "name": "Asian Village",
                                    "path": "/home/parv/Pictures/Wallpapers/old/asian-village.png",
                                    "thumb": "/home/parv/Pictures/Wallpapers/old/asian-village.png"
                                }, {
                                    "name": "Art Institute Oil",
                                    "path": "/home/parv/Pictures/Wallpapers/paintings/art-institute-of-chicago-Wu3NkCmjbWU-unsplash.jpg",
                                    "thumb": "/home/parv/Pictures/Wallpapers/paintings/art-institute-of-chicago-Wu3NkCmjbWU-unsplash.jpg"
                                }, {
                                    "name": "Vintage Nautical Map",
                                    "path": "/home/parv/Pictures/Wallpapers/maps_wp4018194-vintage-world-map-4k-wallpapers.jpg",
                                    "thumb": "/home/parv/Pictures/Wallpapers/maps_wp4018194-vintage-world-map-4k-wallpapers.jpg"
                                }]

                                delegate: Rectangle {
                                    required property var modelData
                                    required property int index
                                    readonly property bool isSelected: !Theme.showWorldMap && Theme.wallpaperPath === modelData.path

                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 64
                                    radius: 0
                                    color: isSelected ? Theme.accentBrass : (wpMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                                    border.color: Theme.frameBorder
                                    border.width: isSelected ? 1.5 : 1

                                    MouseArea {
                                        id: wpMouse

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            Theme.wallpaperPath = modelData.path;
                                            Theme.showWorldMap = false;
                                        }
                                    }

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 6
                                        spacing: 10

                                        // Thumbnail
                                        Rectangle {
                                            Layout.preferredWidth: 70
                                            Layout.fillHeight: true
                                            color: Theme.paperSecondary
                                            border.color: Theme.frameBorder
                                            border.width: 1
                                            clip: true

                                            Image {
                                                anchors.fill: parent
                                                source: modelData.thumb !== "" ? ("file://" + modelData.thumb) : ""
                                                fillMode: Image.PreserveAspectCrop
                                                visible: modelData.thumb !== ""
                                            }

                                            Text {
                                                anchors.centerIn: parent
                                                visible: modelData.thumb === ""
                                                text: "󰸉"
                                                color: Theme.inkMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: 20
                                            }

                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2

                                            Text {
                                                text: modelData.name
                                                color: parent.parent.parent.isSelected ? (Theme.darkMode ? "#191613" : "#261C14") : Theme.inkPrimary
                                                font.family: Theme.fontDisplay
                                                font.pixelSize: 12
                                                font.bold: true
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                text: modelData.path === "" ? "Pure Procedural Canvas" : "Image Background"
                                                color: parent.parent.parent.isSelected ? (Theme.darkMode ? "#231F1A" : "#3C2E21") : Theme.inkMuted
                                                font.family: Theme.fontMono
                                                font.pixelSize: 10
                                            }

                                        }

                                        Text {
                                            text: parent.parent.isSelected ? "󰄬" : ""
                                            color: Theme.darkMode ? "#191613" : "#261C14"
                                            font.family: Theme.fontMono
                                            font.pixelSize: 16
                                            font.bold: true
                                            Layout.rightMargin: 6
                                        }

                                    }

                                }

                            }

                        }

                        // Sliders: Opacity & Fiber Roughness
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 12

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 16

                                Text {
                                    text: "Wallpaper Blend Opacity: " + Math.round(Theme.wallpaperOpacity * 100) + "%"
                                    color: Theme.inkPrimary
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 200
                                }

                                Slider {
                                    Layout.fillWidth: true
                                    from: 0.1
                                    to: 1
                                    stepSize: 0.05
                                    value: Theme.wallpaperOpacity
                                    onMoved: Theme.wallpaperOpacity = value
                                }

                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 16

                                Text {
                                    text: "Fiber Grain Roughness: " + Math.round(Theme.textureRoughness * 100) + "%"
                                    color: Theme.inkPrimary
                                    font.family: Theme.fontDisplay
                                    font.pixelSize: 12
                                    Layout.preferredWidth: 200
                                }

                                Slider {
                                    Layout.fillWidth: true
                                    from: 0.1
                                    to: 0.9
                                    stepSize: 0.05
                                    value: Theme.textureRoughness
                                    onMoved: Theme.textureRoughness = value
                                }

                            }

                        }

                    }

                }

            }

        }

    }

}
