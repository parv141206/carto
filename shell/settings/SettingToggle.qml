import QtQuick
import QtQuick.Layouts
import ".."

// A labelled on/off pill.
RowLayout {
    id: row

    property string label: ""
    property string description: ""
    property bool checked: false

    signal toggled()

    Layout.fillWidth: true
    spacing: 16

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 2

        Text {
            Layout.fillWidth: true
            text: row.label
            color: Theme.inkPrimary
            font.family: Theme.fontDisplay
            font.pixelSize: 12
            elide: Text.ElideRight
        }

        Text {
            Layout.fillWidth: true
            text: row.description
            color: Theme.inkMuted
            font.family: Theme.fontMono
            font.pixelSize: 10
            wrapMode: Text.Wrap
            visible: text !== ""
        }
    }

    Rectangle {
        Layout.preferredWidth: 46
        Layout.preferredHeight: 24
        radius: 12
        color: row.checked ? Theme.accentBrass : Theme.selectionBg
        border.color: Theme.frameBorder
        border.width: 1

        Rectangle {
            width: 18
            height: 18
            radius: 9
            anchors.verticalCenter: parent.verticalCenter
            x: row.checked ? parent.width - width - 3 : 3
            color: row.checked ? Theme.onAccent : Theme.inkMuted

            Behavior on x {
                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: row.toggled()
        }
    }
}
