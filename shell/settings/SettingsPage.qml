import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."

// =============================================================================
// SETTINGS PAGE — scroll container for one settings category.
//
// Children are laid out in a column whose implicit height drives the scroll
// extent, so every page scrolls correctly no matter how tall it grows.
// =============================================================================
ScrollView {
    id: page

    default property alias pageContent: column.data
    readonly property int pad: 28

    contentWidth: availableWidth
    ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
    ScrollBar.vertical.policy: ScrollBar.AsNeeded

    Item {
        width: page.availableWidth
        height: column.implicitHeight + (page.pad * 2)

        ColumnLayout {
            id: column

            x: page.pad
            y: page.pad
            width: Math.max(0, parent.width - (page.pad * 2))
            spacing: 20
        }

    }

}
