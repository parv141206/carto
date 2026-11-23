import QtQuick
import Quickshell
import Quickshell.Wayland
import "."
import "frame"
import "panels"

// =============================================================================
// CARTO — the Cartographer's Drafting Table.
//
// Every surface is instantiated once PER SCREEN through Variants, so plugging
// in a projector or smart board gives that screen its own frame, chart grid and
// drawers rather than leaving it bare. A PanelWindow with no `screen` set binds
// to a single output, which left the external display unframed in extend mode.
// =============================================================================
ShellRoot {
    id: root

    // 1. Desktop drafting canvas & chart grid — one per screen.
    Variants {
        model: Quickshell.screens

        delegate: BackgroundCanvas {
            required property var modelData

            screen: modelData
        }

    }

    // 2. The 4-sided frame — one set per screen.
    Variants {
        model: Quickshell.screens

        delegate: TopFrame {
            required property var modelData

            screen: modelData
        }

    }

    Variants {
        model: Quickshell.screens

        delegate: BottomFrame {
            required property var modelData

            screen: modelData
        }

    }

    Variants {
        model: Quickshell.screens

        delegate: LeftFrame {
            required property var modelData

            screen: modelData
        }

    }

    Variants {
        model: Quickshell.screens

        delegate: RightFrame {
            required property var modelData

            screen: modelData
        }

    }

    // 3. Grid-following drawers. Only on the focused screen: a drawer is a
    //    single modal surface, not something to duplicate onto the projector.
    DrawerHost {
    }

    // 4. Idle inhibitor. Held while presenting so the machine never blanks or
    //    suspends mid-talk, and released the moment presentation mode ends.
    PanelWindow {
        id: inhibitorHost

        WlrLayershell.layer: WlrLayer.Background
        WlrLayershell.exclusiveZone: 0
        // A zero-size, transparent surface: it exists only to carry the
        // idle-inhibit protocol object.
        implicitWidth: 1
        implicitHeight: 1
        color: "transparent"
        visible: Displays.presentationMode

        anchors {
            top: true
            left: true
        }

        IdleInhibitor {
            window: inhibitorHost
            enabled: Displays.presentationMode
        }

    }

}
