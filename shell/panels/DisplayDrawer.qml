import QtQuick
import QtQuick.Layouts
import ".."
import "../widgets"

// =============================================================================
// DISPLAY DRAWER — external screens, projectors and smart boards.
//
// The big layout buttons come first because that is what matters when a cable
// has just been plugged in and people are waiting. Per-output detail is below.
// =============================================================================
CartoCard {
    id: displayPanel

    function layoutGlyph(id) {
        switch (id) {
        case "mirror":
            return "󰹑";
        case "extend":
            return "󰍺";
        case "external-only":
            return "󰍹";
        case "internal-only":
            return "󰌢";
        default:
            return "󰍹";
        }
    }

    function drawerOpened() {
        Displays.refresh();
    }

    title: "Displays"
    subtitle: Displays.externalConnected ? ("External connected • " + Displays.externalName) : "No external display"
    iconSymbol: "󰍹"

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // --- Presentation mode: the one button that matters on stage --------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 52
            radius: 0
            color: Displays.presentationMode ? Theme.accentBrass : (presentMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
            border.color: Displays.presentationMode ? Theme.accentBrass : Theme.frameBorder
            border.width: 1.5
            opacity: Displays.externalConnected || Displays.presentationMode ? 1 : 0.45

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 10

                Text {
                    text: "󰐨"
                    color: Displays.presentationMode ? Theme.onAccent : Theme.accentBrass
                    font.family: Theme.fontMono
                    font.pixelSize: 24
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1

                    Text {
                        text: Displays.presentationMode ? "PRESENTATION MODE ON" : "START PRESENTATION"
                        color: Displays.presentationMode ? Theme.onAccent : Theme.inkPrimary
                        font.family: Theme.fontTitle
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 1
                    }

                    Text {
                        Layout.fillWidth: true
                        text: Displays.presentationMode ? "Mirrored • no sleep • notifications held" : "Mirror the screen, hold notifications, stay awake"
                        color: Displays.presentationMode ? Theme.onAccentMuted : Theme.inkMuted
                        font.family: Theme.fontMono
                        font.pixelSize: 9
                        elide: Text.ElideRight
                    }

                }

            }

            MouseArea {
                id: presentMouse

                anchors.fill: parent
                hoverEnabled: true
                enabled: Displays.externalConnected || Displays.presentationMode
                cursorShape: Qt.PointingHandCursor
                onClicked: Displays.togglePresentationMode()
            }

        }

        // --- Layout presets ---------------------------------------------------
        GridLayout {
            Layout.fillWidth: true
            columns: 2
            rowSpacing: 5
            columnSpacing: 5
            enabled: Displays.externalConnected
            opacity: enabled ? 1 : 0.45

            Repeater {
                model: [{
                    "id": "mirror",
                    "label": "Mirror",
                    "hint": "Same picture on both"
                }, {
                    "id": "extend",
                    "label": "Extend",
                    "hint": "Second desktop, to the right"
                }, {
                    "id": "external-only",
                    "label": "External only",
                    "hint": "Laptop panel off"
                }, {
                    "id": "internal-only",
                    "label": "Laptop only",
                    "hint": "External off"
                }]

                delegate: Rectangle {
                    id: layoutBtn

                    required property var modelData

                    readonly property bool isCurrent: Displays.layout === modelData.id

                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    radius: 0
                    color: isCurrent ? Theme.accentBrass : (lMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                    border.color: Theme.frameBorder
                    border.width: isCurrent ? 1.5 : 1

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 9
                        anchors.rightMargin: 9
                        spacing: 8

                        Text {
                            text: displayPanel.layoutGlyph(layoutBtn.modelData.id)
                            color: layoutBtn.isCurrent ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 18
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            Text {
                                Layout.fillWidth: true
                                text: layoutBtn.modelData.label
                                color: layoutBtn.isCurrent ? Theme.onAccent : Theme.inkPrimary
                                font.family: Theme.fontDisplay
                                font.pixelSize: 12
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: layoutBtn.modelData.hint
                                color: layoutBtn.isCurrent ? Theme.onAccentMuted : Theme.inkMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 8
                                elide: Text.ElideRight
                            }

                        }

                    }

                    MouseArea {
                        id: lMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            switch (layoutBtn.modelData.id) {
                            case "mirror":
                                Displays.setMirror();
                                break;
                            case "extend":
                                Displays.setExtend("right");
                                break;
                            case "external-only":
                                Displays.setExternalOnly();
                                break;
                            case "internal-only":
                                Displays.setInternalOnly();
                                break;
                            }
                        }
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: 120
                        }

                    }

                }

            }

        }

        // --- Per-output detail -------------------------------------------------
        ListView {
            id: outputList

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: Displays.connectors
            spacing: 5

            delegate: Rectangle {
                id: outRow

                required property var modelData

                readonly property var mon: Displays.monitorByName(modelData.name)
                readonly property bool active: mon !== null && !mon.disabled

                width: outputList.width
                height: outCol.implicitHeight + 16
                radius: 0
                color: Theme.paperBase
                border.color: active ? Theme.accentBrass : Theme.frameBorder
                border.width: active ? 1.5 : 1
                opacity: modelData.connected ? 1 : 0.5

                ColumnLayout {
                    id: outCol

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Text {
                            text: outRow.modelData.isInternal ? "󰌢" : "󰍹"
                            color: outRow.active ? Theme.accentBrass : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 16
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            Text {
                                Layout.fillWidth: true
                                text: outRow.modelData.name + (outRow.mon && outRow.mon.description ? ("  " + outRow.mon.description) : "")
                                color: Theme.inkPrimary
                                font.family: Theme.fontMono
                                font.pixelSize: 11
                                font.bold: true
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                text: {
                                    if (!outRow.modelData.connected)
                                        return "No cable • " + outRow.modelData.card;

                                    if (!outRow.mon)
                                        return "Connected, not configured • " + outRow.modelData.card;

                                    if (outRow.mon.disabled)
                                        return "Connected, switched off";

                                    var line = outRow.mon.width + "×" + outRow.mon.height + " @ " + outRow.mon.refreshRate.toFixed(0) + "Hz  ×" + outRow.mon.scale;
                                    if (outRow.mon.mirrorOf && outRow.mon.mirrorOf !== "none")
                                        line += "  ⇢ mirroring " + outRow.mon.mirrorOf;

                                    return line;
                                }
                                color: outRow.active ? Theme.inkSecondary : Theme.inkMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                elide: Text.ElideRight
                            }

                        }

                        // Power toggle for this output
                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: 20
                            radius: 0
                            color: outRow.active ? Theme.accentBrass : "transparent"
                            border.color: Theme.frameBorder
                            border.width: 1
                            visible: outRow.modelData.connected

                            Text {
                                anchors.centerIn: parent
                                text: outRow.active ? "ON" : "OFF"
                                color: outRow.active ? Theme.onAccent : Theme.inkMuted
                                font.family: Theme.fontMono
                                font.pixelSize: 9
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (outRow.active)
                                        Displays.disableOutput(outRow.modelData.name);
                                    else
                                        Displays.enableOutput(outRow.modelData.name, "preferred", 1);
                                }
                            }

                        }

                    }

                    // Mode picker for an active output
                    Flow {
                        Layout.fillWidth: true
                        spacing: 4
                        visible: outRow.active && Displays.modesFor(outRow.modelData.name).length > 0

                        Repeater {
                            model: Displays.modesFor(outRow.modelData.name)

                            delegate: Rectangle {
                                id: modeChip

                                required property string modelData

                                readonly property bool isCurrent: outRow.mon && (Math.abs(Displays.parseMode(modelData).w - outRow.mon.width) < 1 && Math.abs(Displays.parseMode(modelData).h - outRow.mon.height) < 1 && Math.abs(Displays.parseMode(modelData).hz - outRow.mon.refreshRate) < 1)

                                width: modeLabel.implicitWidth + 12
                                height: 20
                                radius: 0
                                color: isCurrent ? Theme.accentBrass : (modeMouse.containsMouse ? Theme.selectionBg : "transparent")
                                border.color: Theme.frameBorder
                                border.width: 1

                                Text {
                                    id: modeLabel

                                    anchors.centerIn: parent
                                    text: modeChip.modelData.replace("Hz", "")
                                    color: modeChip.isCurrent ? Theme.onAccent : Theme.inkSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 9
                                }

                                MouseArea {
                                    id: modeMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Displays.setMode(outRow.modelData.name, modeChip.modelData)
                                }

                            }

                        }

                    }

                    // Scale picker
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        visible: outRow.active

                        Text {
                            text: "Scale"
                            color: Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 9
                        }

                        Repeater {
                            model: [1, 1.25, 1.5, 2]

                            delegate: Rectangle {
                                id: scaleChip

                                required property real modelData

                                readonly property bool isCurrent: outRow.mon && Math.abs(outRow.mon.scale - modelData) < 0.01

                                width: 34
                                height: 20
                                radius: 0
                                color: isCurrent ? Theme.accentBrass : (scaleMouse.containsMouse ? Theme.selectionBg : "transparent")
                                border.color: Theme.frameBorder
                                border.width: 1

                                Text {
                                    anchors.centerIn: parent
                                    text: "×" + scaleChip.modelData
                                    color: scaleChip.isCurrent ? Theme.onAccent : Theme.inkSecondary
                                    font.family: Theme.fontMono
                                    font.pixelSize: 9
                                }

                                MouseArea {
                                    id: scaleMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Displays.setScale(outRow.modelData.name, scaleChip.modelData)
                                }

                            }

                        }

                    }

                }

            }

        }

        // --- Status / errors ---------------------------------------------------
        Text {
            Layout.fillWidth: true
            text: Displays.lastError
            color: Theme.accentAlert
            font.family: Theme.fontMono
            font.pixelSize: 9
            wrapMode: Text.Wrap
            visible: text !== ""
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Text {
                Layout.fillWidth: true
                text: Displays.externalConnected ? "Plug detected — pick a layout above." : "Plug in HDMI or USB-C and this list updates by itself."
                color: Theme.inkMuted
                font.family: Theme.fontMono
                font.pixelSize: 9
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.preferredWidth: 58
                Layout.preferredHeight: 22
                radius: 0
                color: rescanMouse.containsMouse ? Theme.selectionBg : "transparent"
                border.color: Theme.frameBorder
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "Rescan"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }

                MouseArea {
                    id: rescanMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Displays.refresh()
                }

            }

        }

    }

}
