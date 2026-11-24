import QtQuick
import qs
import qs.components

// A colour off the active palette. Same pill as Pick, so it reads as one of
// the family: label on the left, then the choices. The one in use carries a
// ring; the last chip opens hyprpicker for anything not in the palette.
Rectangle {
    id: root

    property string label
    property var opts: []            // hex strings
    property string cur: ""          // hex in use
    property bool picker: true       // show the hyprpicker chip
    signal picked(string hex)
    signal pickScreen

    readonly property real cell: 42
    readonly property int count: opts.length + (picker ? 1 : 0)

    width: head.width + count * cell + 16
    height: 64
    radius: Theme.corner(32)
    color: Theme.s2
    border { width: activeFocus ? 1 : 0; color: Theme.fg }
    activeFocusOnTab: true
    Keys.onPressed: e => {
        const n = root.opts.length;
        if (!n) return;
        let i = root.opts.indexOf(root.cur);
        if (e.key === Qt.Key_Left) root.picked(root.opts[(Math.max(i, 0) + n - 1) % n]);
        else if (e.key === Qt.Key_Right || e.key === Qt.Key_Space) root.picked(root.opts[(i + 1) % n]);
        else return;
        e.accepted = true;
    }

    Lb {
        id: head
        anchors.verticalCenter: parent.verticalCenter
        leftPadding: 28
        rightPadding: 14
        text: root.label
        color: root.activeFocus ? Theme.fg : Theme.grey
    }

    Row {
        x: head.width + 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        Repeater {
            model: root.opts
            Item {
                required property string modelData
                required property int index
                readonly property bool now: modelData.toLowerCase() === root.cur.toLowerCase()
                width: root.cell
                height: root.cell
                // ring on the one in use
                Rectangle {
                    anchors.centerIn: parent
                    width: 38
                    height: 38
                    radius: 19
                    color: "transparent"
                    border { width: 2; color: parent.now ? Theme.fg : "transparent" }
                    Behavior on border.color { ColorAnimation { duration: Theme.t } }
                }
                Rectangle {
                    anchors.centerIn: parent
                    width: 26
                    height: 26
                    radius: 13
                    color: parent.modelData
                    border { width: 1; color: Theme.s3 }   // a black chip on black
                }
                TapHandler { onTapped: { root.forceActiveFocus(); root.picked(parent.modelData); } }
                HoverHandler { cursorShape: Qt.PointingHandCursor }
            }
        }

        // anything not in the palette: eyedropper
        Item {
            visible: root.picker
            width: root.cell
            height: root.cell
            Rectangle {
                anchors.centerIn: parent
                width: 26
                height: 26
                radius: 13
                color: "transparent"
                border { width: 1; color: Theme.grey }
                Lb {
                    anchors.centerIn: parent
                    px: 11
                    text: "+"
                    color: Theme.grey
                }
            }
            TapHandler { onTapped: root.pickScreen() }
            HoverHandler { cursorShape: Qt.PointingHandCursor }
        }
    }
}
