import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Notifications
import ".."
import "../widgets"

// =============================================================================
// NOTIFICATIONS DRAWER — view over the shared notification server.
//
// The server itself lives in the Notifications singleton so that notifications
// keep arriving while this drawer is closed (and therefore unloaded).
// =============================================================================
CartoCard {
    id: notifsPanel

    // Newest first.
    readonly property var entries: Notifications.list.slice().reverse()

    function urgencyColor(n) {
        if (!n)
            return Theme.accentBrass;

        if (n.urgency === NotificationUrgency.Critical)
            return Theme.accentAlert;

        if (n.urgency === NotificationUrgency.Low)
            return Theme.inkMuted;

        return Theme.accentBrass;
    }

    title: "Notifications"
    subtitle: {
        var tail = Notifications.count === 0 ? "Nothing new" : (Notifications.count + " in the log");
        return Theme.doNotDisturb ? ("Do Not Disturb • " + tail) : tail;
    }
    iconSymbol: Theme.doNotDisturb ? "󰂛" : "󰂚"

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // --- Controls --------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 126
                Layout.preferredHeight: 24
                radius: 0
                color: Theme.doNotDisturb ? Theme.accentBrass : (dndMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: Theme.doNotDisturb ? "󰂛 DND On" : "󰂚 DND Off"
                    color: Theme.doNotDisturb ? Theme.onAccent : Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                    font.bold: true
                }

                MouseArea {
                    id: dndMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Theme.doNotDisturb = !Theme.doNotDisturb
                }

            }

            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                Layout.preferredWidth: 80
                Layout.preferredHeight: 24
                radius: 0
                color: clearMouse.containsMouse ? Theme.selectionBg : Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1
                opacity: Notifications.count > 0 ? 1 : 0.4

                Text {
                    anchors.centerIn: parent
                    text: "Clear all"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 10
                }

                MouseArea {
                    id: clearMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: Notifications.count > 0
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Notifications.dismissAll()
                }

            }

        }

        // --- Log --------------------------------------------------------------
        ListView {
            id: notifList

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            visible: notifsPanel.entries.length > 0
            model: notifsPanel.entries
            spacing: 6

            delegate: Rectangle {
                id: notifRow

                required property var modelData

                width: notifList.width
                height: contentCol.implicitHeight + 16
                color: Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1

                // Urgency stripe
                Rectangle {
                    anchors.left: parent.left
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 1
                    width: 3
                    color: notifsPanel.urgencyColor(notifRow.modelData)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    anchors.leftMargin: 12
                    spacing: 10

                    ColumnLayout {
                        id: contentCol

                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: notifRow.modelData ? (notifRow.modelData.appName || "System") : ""
                            color: Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 9
                            font.letterSpacing: 1
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: notifRow.modelData ? notifRow.modelData.summary : ""
                            color: Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: notifRow.modelData ? notifRow.modelData.body : ""
                            color: Theme.inkSecondary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                            wrapMode: Text.Wrap
                            maximumLineCount: 3
                            elide: Text.ElideRight
                            visible: text !== ""
                        }

                        // Notification actions, if the sender offered any.
                        RowLayout {
                            Layout.topMargin: 2
                            spacing: 6
                            visible: notifRow.modelData && notifRow.modelData.actions && notifRow.modelData.actions.length > 0

                            Repeater {
                                model: notifRow.modelData ? notifRow.modelData.actions : []

                                delegate: Rectangle {
                                    id: actionChip

                                    required property var modelData

                                    implicitWidth: actionLabel.implicitWidth + 14
                                    implicitHeight: 20
                                    color: actionMouse.containsMouse ? Theme.selectionBg : "transparent"
                                    border.color: Theme.frameBorder
                                    border.width: 1

                                    Text {
                                        id: actionLabel

                                        anchors.centerIn: parent
                                        text: actionChip.modelData ? actionChip.modelData.text : ""
                                        color: Theme.inkPrimary
                                        font.family: Theme.fontMono
                                        font.pixelSize: 10
                                    }

                                    MouseArea {
                                        id: actionMouse

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            if (actionChip.modelData)
                                                actionChip.modelData.invoke();

                                        }
                                    }

                                }

                            }

                        }

                    }

                    Text {
                        Layout.alignment: Qt.AlignTop
                        text: "✕"
                        color: dismissMouse.containsMouse ? Theme.accentAlert : Theme.inkMuted
                        font.pixelSize: 12

                        MouseArea {
                            id: dismissMouse

                            anchors.fill: parent
                            anchors.margins: -6
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (notifRow.modelData)
                                    notifRow.modelData.dismiss();

                            }
                        }

                    }

                }

            }

        }

        // Empty state, as a sibling of the list rather than a child of it
        // (a visible child of a ListView is parented into its scrolling content).
        Text {
            Layout.fillWidth: true
            Layout.fillHeight: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            visible: notifsPanel.entries.length === 0
            text: "No notifications"
            color: Theme.inkMuted
            font.family: Theme.fontDisplay
            font.pixelSize: 13
        }

    }

}
