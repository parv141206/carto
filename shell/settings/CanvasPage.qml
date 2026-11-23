import Qt.labs.folderlistmodel
import QtQuick
import QtQuick.Layouts
import ".."
import "."

// =============================================================================
// CANVAS PAGE — world map, wallpaper, texture.
//
// The gallery browses the wallpaper directory instead of listing a handful of
// hardcoded absolute paths, so it works on any machine and picks up new files.
// =============================================================================
ColumnLayout {
    id: root

    // Directory currently being browsed.
    property string browseDir: Theme.wallpaperDir

    function parentDir(path) {
        var idx = path.lastIndexOf("/");
        return idx > 0 ? path.substring(0, idx) : "/";
    }

    function baseName(path) {
        var idx = path.lastIndexOf("/");
        return idx >= 0 ? path.substring(idx + 1) : path;
    }

    spacing: 20

    SettingHeading {
        text: "DESKTOP CANVAS"
    }

    // --- World map card ----------------------------------------------------
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 68
        radius: 0
        color: Theme.showWorldMap ? Theme.selectionBg : Theme.paperBase
        border.color: Theme.showWorldMap ? Theme.accentBrass : Theme.frameBorder
        border.width: Theme.showWorldMap ? 1.5 : 1

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Theme.showWorldMap = !Theme.showWorldMap
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 14

            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 44
                radius: 0
                color: Theme.showWorldMap ? Theme.accentBrass : Theme.paperSecondary
                border.color: Theme.frameBorder
                border.width: 1

                Text {
                    anchors.centerIn: parent
                    text: "󰆊"
                    color: Theme.showWorldMap ? Theme.onAccent : Theme.inkMuted
                    font.family: Theme.fontMono
                    font.pixelSize: 22
                }

            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 3

                RowLayout {
                    spacing: 8

                    Text {
                        text: "REAL-TIME VECTOR WORLD MAP"
                        color: Theme.inkPrimary
                        font.family: Theme.fontTitle
                        font.pixelSize: 13
                        font.bold: true
                    }

                    Rectangle {
                        height: 16
                        implicitWidth: mapStatusTxt.implicitWidth + 10
                        radius: 0
                        color: "transparent"
                        border.color: Theme.showWorldMap ? Theme.accentSuccess : Theme.frameBorder
                        border.width: 1

                        Text {
                            id: mapStatusTxt

                            anchors.centerIn: parent
                            text: Theme.showWorldMap ? "ACTIVE" : "OFF"
                            color: Theme.showWorldMap ? Theme.accentSuccess : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 9
                            font.bold: true
                        }

                    }

                }

                Text {
                    Layout.fillWidth: true
                    text: Theme.showWorldMap ? "Conformal Miller projection with day/night terminator and hover telemetry." : "Off — showing the wallpaper or bare drafting canvas."
                    color: Theme.inkMuted
                    font.family: Theme.fontDisplay
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }

            }

            Rectangle {
                Layout.preferredWidth: 46
                Layout.preferredHeight: 24
                radius: 12
                color: Theme.showWorldMap ? Theme.accentBrass : Theme.selectionBg
                border.color: Theme.frameBorder
                border.width: 1

                Rectangle {
                    width: 18
                    height: 18
                    radius: 9
                    anchors.verticalCenter: parent.verticalCenter
                    x: Theme.showWorldMap ? parent.width - width - 3 : 3
                    color: Theme.showWorldMap ? Theme.onAccent : Theme.inkMuted

                    Behavior on x {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutCubic
                        }

                    }

                }

            }

        }

    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.frameBorder
        opacity: 0.4
    }

    // --- Wallpaper browser --------------------------------------------------
    SettingHeading {
        text: "WALLPAPER"
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        Rectangle {
            Layout.preferredWidth: 30
            Layout.preferredHeight: 26
            radius: 0
            color: upMouse.containsMouse ? Theme.selectionBg : Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "󰁍"
                color: Theme.inkPrimary
                font.family: Theme.fontMono
                font.pixelSize: 13
            }

            MouseArea {
                id: upMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.browseDir = root.parentDir(root.browseDir)
            }

        }

        Text {
            Layout.fillWidth: true
            text: root.browseDir
            color: Theme.inkSecondary
            font.family: Theme.fontMono
            font.pixelSize: 10
            elide: Text.ElideLeft
        }

        Rectangle {
            Layout.preferredWidth: 60
            Layout.preferredHeight: 26
            radius: 0
            color: homeMouse.containsMouse ? Theme.selectionBg : Theme.paperBase
            border.color: Theme.frameBorder
            border.width: 1

            Text {
                anchors.centerIn: parent
                text: "Home"
                color: Theme.inkPrimary
                font.family: Theme.fontMono
                font.pixelSize: 10
            }

            MouseArea {
                id: homeMouse

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.browseDir = Theme.wallpaperDir
            }

        }

    }

    FolderListModel {
        id: folderModel

        folder: "file://" + root.browseDir
        showDirs: true
        showFiles: true
        showDirsFirst: true
        showDotAndDotDot: false
        sortField: FolderListModel.Name
        nameFilters: ["*.png", "*.jpg", "*.jpeg", "*.webp", "*.bmp", "*.avif"]
    }

    // "No wallpaper" option, always available.
    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 44
        radius: 0
        color: Theme.wallpaperPath === "" ? Theme.accentBrass : (noneMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
        border.color: Theme.frameBorder
        border.width: Theme.wallpaperPath === "" ? 1.5 : 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            spacing: 10

            Text {
                text: "󰸉"
                color: Theme.wallpaperPath === "" ? Theme.onAccent : Theme.inkMuted
                font.family: Theme.fontMono
                font.pixelSize: 18
            }

            Text {
                Layout.fillWidth: true
                text: "Drafting canvas (no wallpaper)"
                color: Theme.wallpaperPath === "" ? Theme.onAccent : Theme.inkPrimary
                font.family: Theme.fontDisplay
                font.pixelSize: 12
                font.bold: true
            }

            Text {
                text: Theme.wallpaperPath === "" ? "󰄬" : ""
                color: Theme.onAccent
                font.family: Theme.fontMono
                font.pixelSize: 15
            }

        }

        MouseArea {
            id: noneMouse

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Theme.wallpaperPath = ""
        }

    }

    GridLayout {
        Layout.fillWidth: true
        columns: Math.max(1, Math.floor(root.width / 230))
        rowSpacing: 10
        columnSpacing: 10

        Repeater {
            model: folderModel

            delegate: Rectangle {
                id: wpCard

                required property string fileName
                required property string filePath
                required property bool fileIsDir

                readonly property bool isSelected: !fileIsDir && Theme.wallpaperPath === filePath

                Layout.fillWidth: true
                Layout.preferredHeight: 64
                radius: 0
                color: isSelected ? Theme.accentBrass : (wpMouse.containsMouse ? Theme.selectionBg : Theme.paperBase)
                border.color: Theme.frameBorder
                border.width: isSelected ? 1.5 : 1

                MouseArea {
                    id: wpMouse

                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (wpCard.fileIsDir) {
                            root.browseDir = wpCard.filePath;
                        } else {
                            Theme.wallpaperPath = wpCard.filePath;
                            Theme.showWorldMap = false;
                        }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 6
                    spacing: 10

                    Rectangle {
                        Layout.preferredWidth: 70
                        Layout.fillHeight: true
                        radius: 0
                        color: Theme.paperSecondary
                        border.color: Theme.frameBorder
                        border.width: 1
                        clip: true

                        Image {
                            id: thumb

                            anchors.fill: parent
                            anchors.margins: 1
                            source: wpCard.fileIsDir ? "" : ("file://" + wpCard.filePath)
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            // Decode small: a 4K wallpaper does not belong in a
                            // 70px thumbnail's texture memory.
                            sourceSize.width: 140
                            sourceSize.height: 112
                            visible: status === Image.Ready
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !thumb.visible
                            text: wpCard.fileIsDir ? "󰉋" : "󰸉"
                            color: Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 20
                        }

                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            Layout.fillWidth: true
                            text: wpCard.fileName
                            color: wpCard.isSelected ? Theme.onAccent : Theme.inkPrimary
                            font.family: Theme.fontDisplay
                            font.pixelSize: 12
                            font.bold: true
                            elide: Text.ElideMiddle
                        }

                        Text {
                            Layout.fillWidth: true
                            text: wpCard.fileIsDir ? "Folder" : "Image"
                            color: wpCard.isSelected ? Theme.onAccentMuted : Theme.inkMuted
                            font.family: Theme.fontMono
                            font.pixelSize: 10
                        }

                    }

                    Text {
                        Layout.rightMargin: 6
                        text: wpCard.isSelected ? "󰄬" : ""
                        color: Theme.onAccent
                        font.family: Theme.fontMono
                        font.pixelSize: 15
                        font.bold: true
                    }

                }

            }

        }

    }

    SettingNote {
        text: folderModel.count === 0 ? ("Nothing to show in " + root.browseDir + ".") : ""
        visible: text !== ""
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.preferredHeight: 1
        color: Theme.frameBorder
        opacity: 0.4
    }

    SettingSlider {
        label: "Wallpaper blend opacity"
        valueText: Math.round(Theme.wallpaperOpacity * 100) + "%"
        from: 0.1
        to: 1
        stepSize: 0.05
        value: Theme.wallpaperOpacity
        onMoved: function(v) {
            Theme.wallpaperOpacity = v;
        }
    }

    SettingSlider {
        label: "Paper fibre roughness"
        valueText: Math.round(Theme.textureRoughness * 100) + "%"
        from: 0
        to: 1
        stepSize: 0.05
        value: Theme.textureRoughness
        onMoved: function(v) {
            Theme.textureRoughness = v;
        }
    }

    SettingNote {
        text: "Fibre roughness drives how strongly the parchment texture is tiled over the canvas and the frame."
    }

}
