import QtQuick
import QtQuick.Layouts
import ".."

Rectangle {
    id: cardRoot

    property string title: ""
    property string subtitle: ""
    property string iconSymbol: ""
    default property alias content: innerContainer.data

    radius: 0
    color: Theme.paperSecondary
    border.color: Theme.frameBorder
    border.width: 1

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: cardRoot.iconSymbol
                color: Theme.inkPrimary
                font.family: Theme.fontMono
                font.pixelSize: 22
                visible: cardRoot.iconSymbol !== ""
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    text: cardRoot.title
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 15
                    font.bold: true
                }

                Text {
                    text: cardRoot.subtitle
                    color: Theme.inkMuted
                    font.family: Theme.fontDisplay
                    font.italic: true
                    font.pixelSize: 11
                    visible: cardRoot.subtitle !== ""
                }
            }

            // Close button (sharp square)
            Rectangle {
                width: 26
                height: 26
                radius: 0
                color: closeMouse.containsMouse ? Theme.selectionBg : "transparent"
                border.color: closeMouse.containsMouse ? Theme.frameBorder : "transparent"
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "✕"
                    color: Theme.inkPrimary
                    font.pixelSize: 14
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

        // Separator Line
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.frameBorder
            opacity: 0.5
        }

        // Main Inner Content
        Item {
            id: innerContainer
            Layout.fillWidth: true
            Layout.fillHeight: true
        }
    }
}
