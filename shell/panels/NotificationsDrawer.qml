import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Services.Notifications
import ".."
import "../widgets"

CartoCard {
    id: notifsPanel

    title: "Notifications"
    subtitle: "Recent Notifications"
    iconSymbol: "󰂚"

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: (NotificationServer.trackedNotifications) ? NotificationServer.trackedNotifications.values : []
            spacing: 8

            delegate: Rectangle {
                required property var modelData
                required property int index

                width: ListView.view.width
                height: 58
                color: Theme.paperBase
                border.color: Theme.frameBorder
                border.width: 1

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 10

                    Text {
                        text: "󰍡"
                        color: Theme.accentBrass
                        font.family: Theme.fontMono
                        font.pixelSize: 18
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: modelData.summary
                            color: Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            text: modelData.body
                            color: Theme.inkSecondary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }

                    Text {
                        text: "✕"
                        color: Theme.inkMuted
                        font.pixelSize: 11

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: modelData.dismiss()
                        }
                    }
                }
            }

            // Empty state placeholder
            Text {
                anchors.centerIn: parent
                visible: !NotificationServer.trackedNotifications || NotificationServer.trackedNotifications.values.length === 0
                text: "No notifications"
                color: Theme.inkMuted
                font.family: Theme.fontDisplay
                font.pixelSize: 13
            }
        }
    }
}
