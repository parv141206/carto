import QtQuick
import Quickshell
import "."
import "frame"
import "panels"

ShellRoot {
    id: root

    // 1. Desktop Drafting Canvas & Grid
    BackgroundCanvas {}

    // 2. The 4-Sided Frame
    TopFrame {}
    BottomFrame {}
    LeftFrame {}
    RightFrame {}

    // 3. Grid-Following Drawers Host
    DrawerHost {}
}
