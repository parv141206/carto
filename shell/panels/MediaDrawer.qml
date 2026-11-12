import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Services.Mpris
import ".."
import "../widgets"

CartoCard {
    id: mediaPanel

    title: "Media Player"
    subtitle: "Now Playing • MPRIS"
    iconSymbol: "󰎆"

    readonly property var activePlayer: (Mpris.players.values.length > 0) ? Mpris.players.values[0] : null

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            // Album / Media Art Emblem (Sharp Square, Monochromatic)
            Rectangle {
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                radius: 0
                color: Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "󰎆"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 28
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    Layout.fillWidth: true
                    text: (activePlayer && activePlayer.trackTitle !== "") ? activePlayer.trackTitle : "No media playing"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 15
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: (activePlayer && activePlayer.trackArtist !== "") ? activePlayer.trackArtist : "Select an audio source or player"
                    color: Theme.inkMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.italic: true
                    elide: Text.ElideRight
                }

                Text {
                    text: "Source: " + (activePlayer ? activePlayer.identity : "None")
                    color: Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }
            }
        }

        // Tactile Scrub Bar (Sharp)
        Rectangle {
            Layout.fillWidth: true
            height: 6
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            Rectangle {
                width: parent.width * 0.42
                height: parent.height
                radius: 0
                color: Theme.accentBrass
            }
        }

        // Media Transport Controls (22px Icons, Monochromatic)
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 24

            TactileIcon {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconSize: 20
                iconSymbol: "󰒮"
                onClicked: if (activePlayer) activePlayer.previous()
            }

            TactileIcon {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                iconSize: 24
                iconSymbol: (activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing) ? "󰏤" : "󰐊"
                isActive: (activePlayer && activePlayer.playbackState === MprisPlaybackState.Playing)
                onClicked: if (activePlayer) activePlayer.togglePlaying()
            }

            TactileIcon {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconSize: 20
                iconSymbol: "󰒭"
                onClicked: if (activePlayer) activePlayer.next()
            }
        }
    }
}
