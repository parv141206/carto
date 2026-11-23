import QtQuick
import QtQuick.Layouts
import Quickshell
import ".."
import "../widgets"

// =============================================================================
// LAUNCHER DRAWER — real application launcher.
//
// Entries come from the XDG desktop database rather than a hardcoded list, and
// filtering rebuilds the model instead of hiding delegates (a hidden delegate
// still reserves its height in a ListView, which leaves gaps in the results).
// =============================================================================
CartoCard {
    id: launcherPanel

    property string filterText: ""
    property int selectedIndex: 0

    readonly property var allApps: {
        var model = DesktopEntries.applications;
        if (!model)
            return [];

        var apps = [];
        var values = model.values;
        for (var i = 0; i < values.length; i++) {
            var entry = values[i];
            if (entry && !entry.noDisplay)
                apps.push(entry);

        }
        apps.sort(function(a, b) {
            return (a.name || "").localeCompare(b.name || "");
        });
        return apps;
    }

    readonly property var results: {
        var needle = filterText.trim().toLowerCase();
        if (needle === "")
            return allApps;

        var scored = [];
        for (var i = 0; i < allApps.length; i++) {
            var app = allApps[i];
            var name = (app.name || "").toLowerCase();
            var generic = (app.genericName || "").toLowerCase();
            var keywords = (app.keywords || "").toString().toLowerCase();
            var comment = (app.comment || "").toLowerCase();
            var rank = -1;
            if (name.indexOf(needle) === 0)
                rank = 0;
            else if (name.indexOf(needle) !== -1)
                rank = 1;
            else if (generic.indexOf(needle) !== -1)
                rank = 2;
            else if (keywords.indexOf(needle) !== -1)
                rank = 3;
            else if (comment.indexOf(needle) !== -1)
                rank = 4;
            if (rank >= 0)
                scored.push({
                "app": app,
                "rank": rank
            });

        }
        scored.sort(function(a, b) {
            if (a.rank !== b.rank)
                return a.rank - b.rank;

            return (a.app.name || "").localeCompare(b.app.name || "");
        });
        var out = [];
        for (var k = 0; k < scored.length; k++) out.push(scored[k].app);
        return out;
    }

    // Called by GridDrawer when the drawer opens.
    function drawerOpened() {
        searchInput.text = "";
        selectedIndex = 0;
        searchInput.forceActiveFocus();
    }

    function launch(entry) {
        if (!entry)
            return ;

        Theme.closeDrawers();
        entry.execute();
    }

    function moveSelection(delta) {
        if (results.length === 0)
            return ;

        selectedIndex = Math.max(0, Math.min(results.length - 1, selectedIndex + delta));
        resultList.positionViewAtIndex(selectedIndex, ListView.Contain);
    }

    title: "Applications"
    subtitle: results.length + " of " + allApps.length + " entries"
    iconSymbol: "󰣇"
    onFilterTextChanged: selectedIndex = 0

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // --- Search ----------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            radius: 0
            color: Theme.paperBase
            border.color: searchInput.activeFocus ? Theme.accentBrass : Theme.frameBorder
            border.width: 1

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                spacing: 8

                Text {
                    text: "󰍉"
                    color: Theme.inkPrimary
                    font.family: Theme.fontMono
                    font.pixelSize: 18
                }

                TextInput {
                    id: searchInput

                    Layout.fillWidth: true
                    color: Theme.inkPrimary
                    font.family: Theme.fontDisplay
                    font.pixelSize: 13
                    focus: true
                    clip: true
                    onTextChanged: launcherPanel.filterText = text
                    Keys.onDownPressed: launcherPanel.moveSelection(1)
                    Keys.onUpPressed: launcherPanel.moveSelection(-1)
                    Keys.onReturnPressed: launcherPanel.launch(launcherPanel.results[launcherPanel.selectedIndex])
                    Keys.onEnterPressed: launcherPanel.launch(launcherPanel.results[launcherPanel.selectedIndex])

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width
                        text: "Search applications…"
                        color: Theme.inkMuted
                        font.family: Theme.fontDisplay
                        font.italic: true
                        font.pixelSize: 13
                        visible: searchInput.text === ""
                        elide: Text.ElideRight
                    }

                }

            }

        }

        // --- Results ----------------------------------------------------------
        ListView {
            id: resultList

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: launcherPanel.results
            spacing: 4
            currentIndex: launcherPanel.selectedIndex

            delegate: Rectangle {
                id: appRow

                required property var modelData
                required property int index

                readonly property bool isSelected: index === launcherPanel.selectedIndex

                width: resultList.width
                height: 50
                radius: 0
                color: isSelected ? Theme.accentBrass : (appMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: 1

                MouseArea {
                    id: appMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: launcherPanel.selectedIndex = appRow.index
                    onClicked: launcherPanel.launch(appRow.modelData)
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 12
                    anchors.rightMargin: 12
                    spacing: 12

                    // Real themed icon, falling back to a drafted glyph.
                    Item {
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 26

                        Image {
                            id: appIcon

                            anchors.fill: parent
                            source: (appRow.modelData && appRow.modelData.icon) ? Quickshell.iconPath(appRow.modelData.icon, true) : ""
                            fillMode: Image.PreserveAspectFit
                            sourceSize.width: 26
                            sourceSize.height: 26
                            asynchronous: true
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            text: "󰣆"
                            color: appRow.isSelected ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontMono
                            font.pixelSize: 20
                            visible: appIcon.status !== Image.Ready
                        }

                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: appRow.modelData ? appRow.modelData.name : ""
                            color: appRow.isSelected ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 13
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            Layout.fillWidth: true
                            text: appRow.modelData ? (appRow.modelData.comment || appRow.modelData.genericName || "") : ""
                            color: appRow.isSelected ? Theme.onAccentMuted : Theme.inkMuted
                            font.family: Theme.fontDisplay
                            font.pixelSize: 11
                            elide: Text.ElideRight
                            visible: text !== ""
                        }

                    }

                }

            }

        }

        Text {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            visible: launcherPanel.results.length === 0
            text: launcherPanel.allApps.length === 0 ? "No desktop entries found." : "No match for “" + launcherPanel.filterText + "”"
            color: Theme.inkMuted
            font.family: Theme.fontDisplay
            font.pixelSize: 12
        }

    }

}
