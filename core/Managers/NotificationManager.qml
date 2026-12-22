import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications as Notifs

// Single owner of the org.freedesktop.Notifications bus name. Both the pill
// toast and the dashboard history read from this object, which avoids two
// NotificationServers competing for the same name.
Item {
    id: root
    visible: false

    property var stateEngine
    property var settings

    property var latest: null
    property string latestSummary: ""
    property string latestBody: ""
    property string latestAppName: ""
    property int latestUrgency: 1

    property alias history: historyModel

    readonly property int count: historyModel.count
    readonly property int historyLimit: root.settings && root.settings.notificationHistoryLimit > 0
        ? root.settings.notificationHistoryLimit
        : 50
    readonly property bool persistEnabled: root.settings ? root.settings.notificationPersist : false
    readonly property string persistPath: (Quickshell.env("HOME") || "") + "/.cache/rosewood_notifications.json"

    property bool persistLoaded: false
    property bool savingPersist: false
    property string lastPersisted: ""

    function dismissLatest() {
        if (root.latest)
            root.latest.dismiss()
        root.latest = null
    }

    function dismissAt(index) {
        if (index < 0 || index >= historyModel.count)
            return

        const item = historyModel.get(index)
        if (item.notifObject) {
            // `dismiss()` emits `closed`, which removes the matching row via
            // notificationClosed(). Removing here as well would delete the
            // next notification from the list.
            item.notifObject.dismiss()
        } else {
            historyModel.remove(index)
            root.persistHistory()
        }
    }

    function clearAll() {
        for (let i = historyModel.count - 1; i >= 0; --i) {
            const item = historyModel.get(i)
            if (item.notifObject)
                item.notifObject.dismiss()
        }

        historyModel.clear()
        root.latest = null
        root.persistHistory()
    }

    function notificationClosed(notification, reason) {
        if (root.latest === notification)
            root.latest = null

        // Expiration should only hide the toast. Keep the notification in the
        // dashboard history until the user dismisses it, unless the user turns
        // that behavior off in settings.
        if (reason === Notifs.NotificationCloseReason.Expired
                && (!root.settings || root.settings.keepExpiredNotifications)) {
            for (let i = 0; i < historyModel.count; i++) {
                if (historyModel.get(i).notifObject === notification) {
                    historyModel.setProperty(i, "notifObject", null)
                    break
                }
            }
            return
        }

        root.removeNotification(notification)
    }

    function removeNotification(notification) {
        for (let i = 0; i < historyModel.count; i++) {
            if (historyModel.get(i).notifObject === notification) {
                historyModel.remove(i)
                break
            }
        }

        if (root.latest === notification)
            root.latest = null

        root.persistHistory()
    }

    function trimHistory() {
        while (historyModel.count > root.historyLimit) {
            const index = historyModel.count - 1
            const item = historyModel.get(index)
            const notification = item.notifObject

            if (notification) {
                notification.dismiss()
                // A dismiss may synchronously remove the row through
                // notificationClosed(); only remove it here if it survived.
                if (historyModel.count > index && historyModel.get(index).notifObject === notification)
                    historyModel.remove(index)
            } else {
                historyModel.remove(index)
            }
        }
    }

    function persistHistory() {
        if (!root.persistEnabled)
            return
        const entries = []
        for (let i = 0; i < historyModel.count; i++) {
            const item = historyModel.get(i)
            entries.push({
                "summary": item.notifSummary || "",
                "body": item.notifBody || "",
                "appName": item.notifAppName || "",
                "urgency": item.notifUrgency || 1
            })
        }
        const json = JSON.stringify(entries)
        if (json === root.lastPersisted)
            return
        root.lastPersisted = json
        root.savingPersist = true
        persistFile.setText(json)
        root.savingPersist = false
    }

    function loadPersisted(source) {
        if (!root.persistEnabled || root.persistLoaded)
            return
        if (!source || source.trim() === "")
            return
        let entries
        try {
            entries = JSON.parse(source)
        } catch (error) {
            root.persistLoaded = true
            return
        }
        if (!Array.isArray(entries)) {
            root.persistLoaded = true
            return
        }
        root.persistLoaded = true
        root.lastPersisted = source.trim()
        for (let i = entries.length - 1; i >= 0; i--) {
            const entry = entries[i]
            if (!entry || typeof entry !== "object")
                continue
            const summary = typeof entry.summary === "string" ? entry.summary : ""
            const body = typeof entry.body === "string" ? entry.body : ""
            const appName = typeof entry.appName === "string" ? entry.appName : ""
            if (summary === "" && body === "")
                continue
            let exists = false
            for (let j = 0; j < historyModel.count; j++) {
                const item = historyModel.get(j)
                if (item.notifSummary === summary && item.notifBody === body
                        && item.notifAppName === appName) {
                    exists = true
                    break
                }
            }
            if (!exists) {
                historyModel.insert(0, {
                    "notifSummary": summary,
                    "notifBody": body,
                    "notifAppName": appName,
                    "notifUrgency": typeof entry.urgency === "number" ? entry.urgency : 1,
                    "notifObject": null,
                    "isExpanded": root.settings ? root.settings.notificationExpanded : true
                })
            }
        }
        root.trimHistory()
    }

    Connections {
        target: root.settings

        function onNotificationHistoryLimitChanged() {
            root.trimHistory()
            root.persistHistory()
        }

        function onNotificationPersistChanged() {
            if (root.persistEnabled)
                root.loadPersisted(persistFile.text())
        }
    }

    FileView {
        id: persistFile
        path: root.persistPath
        printErrors: false
        watchChanges: false
        onTextChanged: {
            if (!root.savingPersist)
                root.loadPersisted(persistFile.text())
        }
    }

    ListModel { id: historyModel }

    Notifs.NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true

        onNotification: (notification) => {
            // Tracked notifications survive the signal call and can be
            // dismissed later from the dashboard history.
            notification.tracked = true

            const quiet = root.settings ? root.settings.doNotDisturb : false

            if (!quiet) {
                root.latest = notification
                root.latestSummary = notification.summary || "Notification"
                root.latestBody = notification.body || ""
                root.latestAppName = notification.appName || "System"
                root.latestUrgency = notification.urgency
            }

            historyModel.insert(0, {
                "notifSummary": notification.summary || "",
                "notifBody": notification.body || "",
                "notifAppName": notification.appName || "",
                "notifUrgency": notification.urgency,
                "notifObject": notification,
                "isExpanded": root.settings ? root.settings.notificationExpanded : true,
            })

            // Keep memory bounded even when notifications are never dismissed.
            root.trimHistory()
            root.persistHistory()

            if (root.stateEngine && !quiet)
                root.stateEngine.showNotifications()

            notification.closed.connect((reason) => root.notificationClosed(notification, reason))
        }
    }
}
