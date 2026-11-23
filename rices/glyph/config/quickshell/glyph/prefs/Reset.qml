import QtQuick
import qs
import qs.components

// Put a group of settings back to what the rice ships. Same pill as Pick, but
// it only lights up while something is actually off-default, so a page that is
// already stock reads as stock.
Rectangle {
    id: root

    property string text: "reset"
    property bool dirty: true
    signal hit

    width: lb.width + 56
    height: 64
    radius: Theme.corner(32)
    color: hover.hovered && root.dirty ? Theme.s3 : Theme.s2
    opacity: root.dirty ? 1 : 0.4
    border { width: activeFocus ? 1 : 0; color: Theme.fg }
    activeFocusOnTab: root.dirty
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Space || e.key === Qt.Key_Return) { if (root.dirty) root.hit(); e.accepted = true; }
    }

    Behavior on color { ColorAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
    Behavior on opacity { NumberAnimation { duration: Theme.t; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }

    HoverHandler { id: hover }
    TapHandler { onTapped: if (root.dirty) root.hit() }

    Lb {
        id: lb
        anchors.centerIn: parent
        text: root.text
        color: root.dirty ? (root.activeFocus || hover.hovered ? Theme.fg : Theme.grey) : Theme.mute
    }
}
