import QtQuick
import ".."

// =============================================================================
// TACTILE ICON — a frame control or cornerstone seal.
//
// Cornerstones are sharp x by x squares; frame buttons are circular seals.
// =============================================================================
Item {
    id: buttonRoot

    property string label: ""
    property string iconSymbol: ""
    property bool isActive: false
    property bool isCorner: false
    property int iconSize: isCorner ? 24 : 20
    property alias hovered: mouseArea.containsMouse
    property string tooltip: ""

    signal clicked()
    signal rightClicked()

    Rectangle {
        id: bgBadge

        anchors.centerIn: parent
        width: buttonRoot.isCorner ? parent.width : 26
        height: buttonRoot.isCorner ? parent.height : 26
        radius: buttonRoot.isCorner ? 0 : 13
        color: buttonRoot.isActive ? Theme.accentBrass : (mouseArea.containsMouse ? Theme.selectionBg : "transparent")
        border.color: buttonRoot.isCorner ? Theme.frameBorder : (buttonRoot.isActive || mouseArea.containsMouse ? Theme.frameBorder : Theme.inkMuted)
        border.width: buttonRoot.isActive ? 1.5 : 1

        Behavior on color {
            ColorAnimation {
                duration: 120
            }

        }

        Behavior on border.color {
            ColorAnimation {
                duration: 120
            }

        }

    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: function(mouse) {
            if (mouse.button === Qt.LeftButton)
                buttonRoot.clicked();
            else if (mouse.button === Qt.RightButton)
                buttonRoot.rightClicked();
        }
    }

    Text {
        anchors.centerIn: parent
        text: buttonRoot.iconSymbol !== "" ? buttonRoot.iconSymbol : buttonRoot.label
        // Readable ink on the brass fill, derived from the active palette.
        color: buttonRoot.isActive ? Theme.onAccent : Theme.inkPrimary
        font.family: buttonRoot.iconSymbol !== "" ? Theme.fontMono : Theme.fontDisplay
        font.pixelSize: buttonRoot.iconSize
        font.bold: true
    }

}
