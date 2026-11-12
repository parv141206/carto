import QtQuick
import ".."

Item {
    id: buttonRoot

    property string label: ""
    property string iconSymbol: ""
    property bool isActive: false
    property bool isCorner: false
    property int iconSize: isCorner ? 24 : 20
    property alias hovered: mouseArea.containsMouse

    signal clicked()
    signal rightClicked()

    // Background Badge:
    // If isCorner: sharp square (radius: 0)
    // If frame button: circle badge (like workspace indicator!) with distinct background when active
    Rectangle {
        id: bgBadge
        anchors.centerIn: parent
        width: buttonRoot.isCorner ? parent.width : 26
        height: buttonRoot.isCorner ? parent.height : 26
        radius: buttonRoot.isCorner ? 0 : 13 // Circular seal for buttons like workspace indicator

        color: buttonRoot.isActive
               ? Theme.accentBrass
               : (mouseArea.pressed ? Theme.selectionBg : (mouseArea.containsMouse ? Theme.selectionBg : "transparent"))
        border.color: buttonRoot.isCorner
                      ? Theme.frameBorder
                      : (buttonRoot.isActive ? Theme.frameBorder : (mouseArea.containsMouse ? Theme.frameBorder : Theme.inkMuted))
        border.width: buttonRoot.isActive ? 1.5 : 1

        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor

        onClicked: function(mouse) {
            if (mouse.button === Qt.LeftButton) {
                buttonRoot.clicked();
            } else if (mouse.button === Qt.RightButton) {
                buttonRoot.rightClicked();
            }
        }
    }

    Text {
        anchors.centerIn: parent
        text: buttonRoot.iconSymbol !== "" ? buttonRoot.iconSymbol : buttonRoot.label
        // Monochromatic: dark ink when selected on brass background, normal ink otherwise
        color: buttonRoot.isActive
               ? (Theme.darkMode ? "#191613" : "#261C14")
               : Theme.inkPrimary
        font.family: buttonRoot.iconSymbol !== "" ? Theme.fontMono : Theme.fontDisplay
        font.pixelSize: buttonRoot.iconSize
        font.bold: true
    }
}
