import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import ".."
import "../widgets"

// =============================================================================
// MEDIA DRAWER — MPRIS transport with real album art and a real scrub bar.
// =============================================================================
CartoCard {
    id: mediaPanel

    readonly property var player: (Mpris.players.values.length > 0) ? Mpris.players.values[0] : null
    readonly property bool playing: player !== null && player.playbackState === MprisPlaybackState.Playing
    readonly property bool hasTrack: player !== null && player.length > 0 && player.positionSupported

    property real trackPosition: 0
    property real trackLength: 0
    readonly property real progress: trackLength > 0 ? Math.max(0, Math.min(1, trackPosition / trackLength)) : 0

    function refresh() {
        if (player && player.positionSupported) {
            trackPosition = player.position;
            trackLength = player.length;
        } else {
            trackPosition = 0;
            trackLength = 0;
        }
    }

    function formatTime(seconds) {
        if (!seconds || seconds <= 0)
            return "0:00";

        var total = Math.floor(seconds);
        var m = Math.floor(total / 60);
        var s = total % 60;
        return m + ":" + (s < 10 ? "0" : "") + s;
    }

    function seekTo(fraction) {
        if (player && player.canSeek && trackLength > 0) {
            var target = Math.max(0, Math.min(1, fraction)) * trackLength;
            player.position = target;
            trackPosition = target;
        }
    }

    function drawerOpened() {
        refresh();
    }

    title: "Media Player"
    subtitle: player ? ("Now Playing • " + player.identity) : "No MPRIS player"
    iconSymbol: "󰎆"
    onPlayerChanged: refresh()

    Timer {
        interval: 250
        running: mediaPanel.playing
        repeat: true
        triggeredOnStart: true
        onTriggered: mediaPanel.refresh()
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            // Album art, falling back to a drafted emblem.
            Rectangle {
                Layout.preferredWidth: 64
                Layout.preferredHeight: 64
                radius: 0
                color: Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1
                clip: true

                Image {
                    id: albumArt

                    anchors.fill: parent
                    anchors.margins: 1
                    source: (mediaPanel.player && mediaPanel.player.trackArtUrl) ? mediaPanel.player.trackArtUrl : ""
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: true
                    visible: status === Image.Ready
                }

                Text {
                    anchors.centerIn: parent
                    text: "󰎆"
                    color: Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 28
                    visible: albumArt.status !== Image.Ready
                }

            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    Layout.fillWidth: true
                    text: (mediaPanel.player && mediaPanel.player.trackTitle) ? mediaPanel.player.trackTitle : "No media playing"
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 15
                    font.bold: true
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: (mediaPanel.player && mediaPanel.player.trackArtist) ? mediaPanel.player.trackArtist : "Select an audio source or player"
                    color: Theme.inkMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: 12
                    font.italic: true
                    elide: Text.ElideRight
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: mediaPanel.hasTrack

                    Text {
                        text: mediaPanel.formatTime(mediaPanel.trackPosition)
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Text {
                        text: mediaPanel.formatTime(mediaPanel.trackLength)
                        color: Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 10
                    }

                }

            }

        }

        // --- Scrub bar, driven by the real playback position ----------------
        Rectangle {
            id: scrubTrack

            Layout.fillWidth: true
            Layout.preferredHeight: 6
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1
            opacity: mediaPanel.hasTrack ? 1 : 0.4

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: parent.width * mediaPanel.progress
                radius: 0
                color: Theme.accentBrass
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -6
                enabled: mediaPanel.player !== null && mediaPanel.player.canSeek && mediaPanel.hasTrack
                cursorShape: Qt.PointingHandCursor
                preventStealing: true
                onPressed: function(mouse) {
                    mediaPanel.seekTo(mouse.x / scrubTrack.width);
                }
                onPositionChanged: function(mouse) {
                    if (pressed)
                        mediaPanel.seekTo(mouse.x / scrubTrack.width);

                }
            }

        }

        // --- Transport ------------------------------------------------------
        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: 24

            TactileIcon {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconSize: 20
                iconSymbol: "󰒮"
                enabled: mediaPanel.player !== null
                opacity: enabled ? 1 : 0.4
                onClicked: {
                    if (mediaPanel.player)
                        mediaPanel.player.previous();

                }
            }

            TactileIcon {
                Layout.preferredWidth: 42
                Layout.preferredHeight: 42
                iconSize: 24
                iconSymbol: mediaPanel.playing ? "󰏤" : "󰐊"
                isActive: mediaPanel.playing
                enabled: mediaPanel.player !== null
                opacity: enabled ? 1 : 0.4
                onClicked: {
                    if (mediaPanel.player)
                        mediaPanel.player.togglePlaying();

                }
            }

            TactileIcon {
                Layout.preferredWidth: 36
                Layout.preferredHeight: 36
                iconSize: 20
                iconSymbol: "󰒭"
                enabled: mediaPanel.player !== null
                opacity: enabled ? 1 : 0.4
                onClicked: {
                    if (mediaPanel.player)
                        mediaPanel.player.next();

                }
            }

        }

    }

}
