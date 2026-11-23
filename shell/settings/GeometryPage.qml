import QtQuick
import QtQuick.Layouts
import ".."
import "."

// =============================================================================
// GEOMETRY PAGE — frame thickness and the a x b chart grid.
//
// Exposes every geometry value the shell persists; previously only two of the
// six were reachable from the UI even though all six were written to disk.
// =============================================================================
ColumnLayout {
    id: root

    readonly property real cellW: Theme.cellWidth
    readonly property real cellH: Theme.cellHeight

    spacing: 20

    SettingHeading {
        text: "FRAME GEOMETRY & DRAFTING RULERS"
    }

    // Live readout of the maths in AGENTS.md section 4.
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: liveMaths.implicitHeight + 24
        radius: 0
        color: Theme.paperBase
        border.color: Theme.frameBorder
        border.width: 1

        ColumnLayout {
            id: liveMaths

            anchors.fill: parent
            anchors.margins: 12
            spacing: 3

            Text {
                text: "W × H = " + Math.round(Theme.screenWidth) + " × " + Math.round(Theme.screenHeight) + "   •   x = " + Theme.frameThickness + "px"
                color: Theme.inkPrimary
                font.family: Theme.fontMono
                font.pixelSize: 11
                font.bold: true
            }

            Text {
                text: "inner = " + Math.round(Theme.innerWidth) + " × " + Math.round(Theme.innerHeight) + "   •   grid = " + Theme.gridColumns + " × " + Theme.gridRows
                color: Theme.inkSecondary
                font.family: Theme.fontMono
                font.pixelSize: 11
            }

            Text {
                text: "cell = " + root.cellW.toFixed(2) + " × " + root.cellH.toFixed(2) + "px   •   micro = " + (root.cellW / Theme.microSubdivisions).toFixed(2) + " × " + (root.cellH / Theme.microSubdivisions).toFixed(2) + "px"
                color: Theme.inkMuted
                font.family: Theme.fontMono
                font.pixelSize: 11
            }

        }

    }

    SettingSlider {
        label: "Outer frame thickness (x)"
        valueText: Theme.frameThickness + "px"
        from: 28
        to: 64
        stepSize: 2
        value: Theme.frameThickness
        onMoved: function(v) {
            Theme.frameThickness = Math.round(v);
        }
    }

    SettingSlider {
        label: "Grid columns (a)"
        valueText: "" + Theme.gridColumns
        from: 4
        to: 32
        stepSize: 1
        value: Theme.gridColumns
        onMoved: function(v) {
            Theme.gridColumns = Math.round(v);
        }
    }

    SettingSlider {
        label: "Grid rows (b)"
        valueText: "" + Theme.gridRows
        from: 3
        to: 18
        stepSize: 1
        value: Theme.gridRows
        onMoved: function(v) {
            Theme.gridRows = Math.round(v);
        }
    }

    SettingSlider {
        label: "Micro-grid subdivisions"
        valueText: Theme.microSubdivisions + " × " + Theme.microSubdivisions
        from: 1
        to: 8
        stepSize: 1
        value: Theme.microSubdivisions
        onMoved: function(v) {
            Theme.microSubdivisions = Math.round(v);
        }
    }

    SettingSlider {
        label: "Drafting grid opacity"
        valueText: Math.round(Theme.gridLineOpacity * 100) + "%"
        from: 0.02
        to: 0.5
        stepSize: 0.02
        value: Theme.gridLineOpacity
        onMoved: function(v) {
            Theme.gridLineOpacity = v;
        }
    }

    SettingToggle {
        label: "Show chart grid lines"
        description: "Rules the macro and micro drafting grid across the workspace."
        checked: Theme.showGridLines
        onToggled: Theme.showGridLines = !Theme.showGridLines
    }

    SettingToggle {
        label: "Vignette"
        description: "Soft darkening toward the edges of the drafting canvas."
        checked: Theme.vignetteEnabled
        onToggled: Theme.vignetteEnabled = !Theme.vignetteEnabled
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.frameBorder
        opacity: 0.4
    }

    SettingChoice {
        label: "COMMON GRID RATIOS"
        chipWidth: 118
        current: Theme.gridColumns + "x" + Theme.gridRows
        options: [{
            "value": "16x9",
            "label": "16 × 9"
        }, {
            "value": "12x8",
            "label": "12 × 8"
        }, {
            "value": "20x12",
            "label": "20 × 12"
        }, {
            "value": "24x12",
            "label": "24 × 12"
        }]
        onPicked: function(value) {
            var parts = String(value).split("x");
            Theme.gridColumns = parseInt(parts[0]);
            Theme.gridRows = parseInt(parts[1]);
        }
    }

    SettingNote {
        text: "Drawers snap to whole cells of this grid, so changing a or b also changes every flyout's footprint."
    }

}
