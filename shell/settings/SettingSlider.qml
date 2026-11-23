import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import ".."

// A labelled slider row. `value` is pushed back through onChanged.
RowLayout {
    id: row

    property string label: ""
    property string valueText: ""
    property real from: 0
    property real to: 1
    property real stepSize: 0.05
    property real value: 0

    signal moved(real newValue)

    Layout.fillWidth: true
    spacing: 16

    Text {
        Layout.preferredWidth: 230
        text: row.label + (row.valueText !== "" ? (": " + row.valueText) : "")
        color: Theme.inkPrimary
        font.family: Theme.fontDisplay
        font.pixelSize: 12
        elide: Text.ElideRight
    }

    Slider {
        Layout.fillWidth: true
        from: row.from
        to: row.to
        stepSize: row.stepSize
        value: row.value
        onMoved: row.moved(value)
    }
}
