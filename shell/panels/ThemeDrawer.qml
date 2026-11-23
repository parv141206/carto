import QtQuick
import QtQuick.Layouts
import ".."
import "../widgets"

// =============================================================================
// THEME DRAWER — quick palette selector.
//
// Themes and their swatches come from the Themes catalog (config/themes/*.json),
// so this list can never drift from the palettes actually applied.
// =============================================================================
CartoCard {
    id: themePanel

    title: "Cartographic Themes"
    subtitle: Themes.order.length + " palettes • light & dark"
    iconSymbol: "󰸌"

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        ListView {
            id: themeList

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: Themes.list
            spacing: 5

            delegate: Rectangle {
                id: themeRow

                required property var modelData

                readonly property bool isActive: Theme.activeThemeId === modelData.id

                width: themeList.width
                height: 42
                radius: 0
                color: isActive ? Theme.accentBrass : (tMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: tMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.setTheme(themeRow.modelData.id)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: themeRow.modelData.name
                        color: themeRow.isActive ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontTitle
                        font.pixelSize: 11
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    // Swatch preview for the mode currently in use.
                    RowLayout {
                        spacing: 3

                        Repeater {
                            model: Themes.swatch(themeRow.modelData.id, Theme.darkMode)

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

                Behavior on color {
                    ColorAnimation {
                        duration: 120
                    }

                }

            }

        }

        // Realtime world map toggle
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 30
            color: mapToggleMouse.containsMouse ? Theme.selectionBg : Theme.paperSecondary
            border.color: Theme.showWorldMap ? Theme.accentBrass : Theme.frameBorder
            border.width: 1

            MouseArea {
                id: mapToggleMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Theme.showWorldMap = !Theme.showWorldMap
            }

            Text {
                anchors.centerIn: parent
                text: Theme.showWorldMap ? "󰆊 Realtime World Map: ACTIVE" : "󰆊 Realtime World Map: OFF"
                color: Theme.showWorldMap ? Theme.accentBrass : Theme.inkSecondary
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.bold: true
            }

        }

        // Light / dark toggle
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

            Text {
                anchors.centerIn: parent
                text: Theme.darkMode ? "󰖙 Switch to Light Mode" : "󰖔 Switch to Dark Mode"
                color: Theme.inkPrimary
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.bold: true
            }

        }

    }

}
