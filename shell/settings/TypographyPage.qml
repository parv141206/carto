import QtQuick
import QtQuick.Layouts
import ".."
import "."

// =============================================================================
// TYPOGRAPHY PAGE — the bundled type suite, with load status.
//
// The three display faces ship with the repo under shell/assets/fonts, so this
// page reports whether each one actually loaded rather than just showing a
// sample that silently falls back to a system font.
// =============================================================================
ColumnLayout {
    id: root

    function statusLabel(loader) {
        if (!loader)
            return "missing";

        switch (loader.status) {
        case FontLoader.Ready:
            return "loaded";
        case FontLoader.Loading:
            return "loading…";
        case FontLoader.Error:
            return "FAILED TO LOAD";
        default:
            return "not loaded";
        }
    }

    function statusColor(loader) {
        if (loader && loader.status === FontLoader.Ready)
            return Theme.accentSuccess;

        if (loader && loader.status === FontLoader.Error)
            return Theme.accentAlert;

        return Theme.inkMuted;
    }

    spacing: 20

    SettingHeading {
        text: "ACTIVE TYPOGRAPHY SUITE"
    }

    SettingNote {
        text: "Bundled with the shell under shell/assets/fonts. The monospace face is taken from the system and must provide Nerd Font glyphs for the frame icons."
    }

    Repeater {
        model: [{
            "title": "Display & headings (blackletter)",
            "sample": "Carto — Ancient Script",
            "family": Theme.fontBlackletter,
            "size": 24,
            "loader": Theme.fontLoaderBlackletter
        }, {
            "title": "Titles & badges (classical serif)",
            "sample": "Cinzel — Classical Inscriptions",
            "family": Theme.fontTitle,
            "size": 18,
            "loader": Theme.fontLoaderTitle
        }, {
            "title": "Annotations (handwritten)",
            "sample": "Indie Flower — Marginal Notes",
            "family": Theme.fontHandwritten,
            "size": 18,
            "loader": Theme.fontLoaderHandwritten
        }, {
            "title": "Telemetry & icons (monospace)",
            "sample": "0123456789  󰤨 󰂯 󰾆 󰐥 󰒓",
            "family": Theme.fontMono,
            "size": 16,
            "loader": null
        }]

        delegate: Rectangle {
            id: fontCard

            required property var modelData

            Layout.fillWidth: true
            Layout.preferredHeight: 86
            radius: 0
            color: Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 4

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        Layout.fillWidth: true
                        text: fontCard.modelData.title
                        color: Theme.inkMuted
                        font.family: Theme.fontTitle
                        font.pixelSize: 11
                        elide: Text.ElideRight
                    }

                    Text {
                        text: fontCard.modelData.family
                        color: Theme.inkSecondary
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                    }

                    Text {
                        text: fontCard.modelData.loader ? root.statusLabel(fontCard.modelData.loader) : "system"
                        color: fontCard.modelData.loader ? root.statusColor(fontCard.modelData.loader) : Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        font.bold: true
                    }

                }

                Text {
                    Layout.fillWidth: true
                    text: fontCard.modelData.sample
                    color: Theme.inkPrimary
                    font.family: fontCard.modelData.family
                    font.pixelSize: fontCard.modelData.size
                    elide: Text.ElideRight
                }

            }

        }

    }

    SettingNote {
        text: "If the monospace row shows boxes instead of icons, install a Nerd Font patched monospace face (the shell expects \"" + Theme.fontMono + "\")."
    }

}
