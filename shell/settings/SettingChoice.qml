import QtQuick
import QtQuick.Layouts
import ".."

// A row of mutually exclusive chips. `options` is [{ value, label }].
ColumnLayout {
    id: root

    property string label: ""
    property var options: []
    property var current: undefined
    property int chipWidth: 150

    signal picked(var value)

    Layout.fillWidth: true
    spacing: 8

    Text {
        Layout.fillWidth: true
        text: root.label
        color: Theme.inkPrimary
        font.family: Theme.fontTitle
        font.pixelSize: 13
        font.bold: true
        visible: text !== ""
    }

    Flow {
        Layout.fillWidth: true
        spacing: 10

        Repeater {
            model: root.options

            delegate: Rectangle {
                id: chip

                required property var modelData

                readonly property bool isCurrent: root.current === modelData.value

                width: root.chipWidth
                height: 38
                radius: 0
                color: isCurrent ? Theme.accentBrass : (chipMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: isCurrent ? 1.5 : 1

                Text {
                    anchors.centerIn: parent
                    width: parent.width - 16
                    horizontalAlignment: Text.AlignHCenter
                    text: chip.modelData.label
                    color: chip.isCurrent ? Theme.onAccent : Theme.inkPrimary
                    font.family: Theme.fontTitle
                    font.pixelSize: 11
                    font.bold: chip.isCurrent
                    elide: Text.ElideRight
                }

                MouseArea {
                    id: chipMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.picked(chip.modelData.value)
                }

                Behavior on color {
                    ColorAnimation { duration: 120 }
                }
            }
        }
    }
}
