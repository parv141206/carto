pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "."

// =============================================================================
// NOTIFICATIONS — owns the freedesktop notification server.
//
// NotificationServer is a component that must be instantiated, not a global.
// It lives here as a singleton so notifications keep arriving while the
// notification drawer is closed (and therefore unloaded).
// =============================================================================
QtObject {
    id: notifyRoot

    readonly property var server: notificationServer
    readonly property var list: notificationServer.trackedNotifications ? notificationServer.trackedNotifications.values : []
    readonly property int count: list.length
    // Most recent notification, for the in-frame ticker.
    readonly property var latest: count > 0 ? list[count - 1] : null

    function dismissAll() {
        var items = list.slice();
        for (var i = 0; i < items.length; i++) {
            if (items[i])
                items[i].dismiss();

        }
    }

    property NotificationServer notificationServer: NotificationServer {
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true
        onNotification: function(notification) {
            // Do Not Disturb: accept and track, but never pop a banner.
            notification.tracked = true;
        }
    }

}
