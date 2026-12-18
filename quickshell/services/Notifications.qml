pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    // ---- Current notification (what the island popup shows) -----------------
    property int currentId: 0
    property string title: ""
    property string body: ""
    property string appName: ""
    property string appIcon: ""
    property string image: ""
    // Actions of the current notification ({ identifier, text }) and whether the app
    // still has it open (so invoking them works). Used by the popup's buttons.
    property var currentActions: []
    property bool currentLive: false
    property bool doNotDisturb: false
    property string soundPath: Quickshell.shellDir + "/assets/notification.wav"
    property int soundCooldownMs: 400

    property double _lastSoundTime: 0

    signal shown()
    // The current notification was handled (an action ran), so its popup can go away.
    signal dismissed()

    // ---- History -------------------------------------------------------------
    // Newest first. Roles of each row:
    //   nid         int     notification id (negative for internal ones; "id" is reserved in QML)
    //   appName, appIcon, image, title, body   string
    //   time        int     seconds since epoch
    //   actionsJson string  JSON array of { identifier, text }
    //   live        bool    true while the app's notification is still open, so actions work
    //   critical    bool    urgency == critical
    // Do-not-disturb only silences the popup and the sound: it is still recorded here.
    property alias history: historyModel
    readonly property int count: historyModel.count
    property int maxHistory: 100

    // Notifications that still have a live D-Bus object (only those that carry
    // actions are kept alive), by id. Actions can only be invoked on these.
    property var _live: ({})
    property int _localId: 0

    // Resolves an icon name or path to something an Image can load.
    function iconSource(name: string): string {
        if (!name)
            return "";
        return name.startsWith("/") || name.includes("://")
            ? name
            : Quickshell.iconPath(name, true);
    }

    function playNotificationSound(): void {
        if (root.doNotDisturb)
            return;

        const now = Date.now();
        if (now - root._lastSoundTime < root.soundCooldownMs)
            return;

        root._lastSoundTime = now;
        soundProc.exec(["pw-play", root.soundPath]);
    }

    // Internal notification (e.g. low battery). Shown like any other and kept in the history.
    function show(notifTitle: string, notifBody: string, playSound = true): void {
        // Reset the popup fields so a previous app's icon doesn't stick around.
        root.currentId = 0;
        root.currentActions = [];
        root.currentLive = false;
        root.appName = "Sistema";
        root.appIcon = "";
        root.image = "";
        root.title = notifTitle;
        root.body = notifBody;

        root._localId -= 1;
        root._record({
            nid: root._localId,
            appName: "Sistema",
            appIcon: "",
            image: "",
            title: notifTitle,
            body: notifBody,
            time: Math.floor(Date.now() / 1000),
            actionsJson: "[]",
            live: false,
            critical: false
        });

        if (root.doNotDisturb)
            return;

        if (playSound)
            root.playNotificationSound();
        root.shown();
    }

    // ---- Actions -------------------------------------------------------------

    // Invokes `identifier` on a notification that is still open.
    function invokeAction(nid: int, identifier: string): void {
        const notif = root._live[nid];
        if (!notif)
            return;

        // Read before invoking: a non-resident notification is destroyed afterwards.
        const resident = notif.resident === true;
        const actions = notif.actions;
        for (let i = 0; i < actions.length; i++) {
            if (actions[i].identifier === identifier) {
                actions[i].invoke();
                break;
            }
        }

        if (!resident)
            root.remove(nid);
        if (nid === root.currentId) {
            root.currentActions = [];
            root.currentLive = false;
            root.dismissed();
        }
    }

    // The "default" action is what a click on the notification itself should trigger.
    function hasDefaultAction(nid: int): bool {
        const notif = root._live[nid];
        if (!notif)
            return false;
        for (let i = 0; i < notif.actions.length; i++) {
            if (notif.actions[i].identifier === "default")
                return true;
        }
        return false;
    }

    function invokeDefault(nid: int): void {
        if (root.hasDefaultAction(nid))
            root.invokeAction(nid, "default");
    }

    // ---- History management --------------------------------------------------

    function remove(nid: int): void {
        root._release(nid);
        const idx = root._indexOf(nid);
        if (idx >= 0)
            historyModel.remove(idx);
    }

    function clearHistory(): void {
        const ids = Object.keys(root._live);
        for (const key of ids)
            root._release(Number(key));
        historyModel.clear();
    }

    function _indexOf(nid: int): int {
        for (let i = 0; i < historyModel.count; i++) {
            if (historyModel.get(i).nid === nid)
                return i;
        }
        return -1;
    }

    function _record(entry): void {
        const idx = root._indexOf(entry.nid);
        if (idx >= 0)
            historyModel.remove(idx);
        historyModel.insert(0, entry);

        while (historyModel.count > root.maxHistory) {
            const last = historyModel.count - 1;
            root._release(historyModel.get(last).nid);
            historyModel.remove(last);
        }
    }

    // Stops tracking the live object and tells the app the user closed it.
    function _release(nid: int): void {
        const notif = root._live[nid];
        if (!notif)
            return;
        delete root._live[nid];
        notif.dismiss();
    }

    function _actionList(notif): var {
        const out = [];
        const actions = notif.actions;
        for (let i = 0; i < actions.length; i++)
            out.push({ identifier: actions[i].identifier, text: actions[i].text });
        return out;
    }

    // Keeps a history row in sync with a notification the app updated in place.
    function _sync(notif): void {
        const idx = root._indexOf(notif.id);
        if (idx < 0)
            return;
        historyModel.setProperty(idx, "title", notif.summary || notif.appName || "");
        historyModel.setProperty(idx, "body", notif.body || "");
        historyModel.setProperty(idx, "actionsJson", JSON.stringify(root._actionList(notif)));
    }

    // The app (or the server) closed it: the row stays, but its actions are dead.
    function _onClosed(nid: int): void {
        delete root._live[nid];
        if (nid === root.currentId) {
            root.currentActions = [];
            root.currentLive = false;
        }
        const idx = root._indexOf(nid);
        if (idx < 0)
            return;
        historyModel.setProperty(idx, "live", false);
        historyModel.setProperty(idx, "actionsJson", "[]");
    }

    // Quickshell does NOT emit `notification` again when an app replaces a notification that is
    // still tracked (replaces_id): it updates the existing object in place and only fires the
    // change signal of each property that differs. So updates are picked up from those signals,
    // coalesced because one update fires several of them at once.
    // Limit: a re-send with exactly the same content changes nothing, so nothing fires.
    function _watch(notif): void {
        const nid = notif.id;
        const names = ["summaryChanged", "bodyChanged", "appIconChanged", "imageChanged",
                       "actionsChanged", "urgencyChanged"];
        for (const name of names) {
            const sig = notif[name];
            if (sig && sig.connect)
                sig.connect(() => root._queueUpdate(notif));
        }
        notif.closed.connect(reason => root._onClosed(nid));
    }

    property var _pendingUpdates: ({})

    function _queueUpdate(notif): void {
        root._pendingUpdates[notif.id] = notif;
        updateTimer.restart();
    }

    function _flushUpdates(): void {
        const pending = root._pendingUpdates;
        root._pendingUpdates = {};
        for (const key of Object.keys(pending)) {
            const notif = pending[key];
            // It may have been closed or removed while waiting.
            if (root._live[notif.id] === notif)
                root._onUpdated(notif);
        }
    }

    // An app updated a notification we still hold: announce it again like a new one.
    function _onUpdated(notif): void {
        const hints = notif.hints || {};
        // Progress/OSD style updates (a `value` hint, or the synchronous-replace hint) would pop up
        // and chime constantly: just keep the history row current.
        if (hints["value"] !== undefined || hints["x-canonical-private-synchronous"] !== undefined) {
            root._sync(notif);
            return;
        }

        const actions = root._actionList(notif);
        root._present(notif, actions, actions.length > 0);

        // Nothing left to invoke: close it so the app's next replaces_id starts a fresh one.
        if (actions.length === 0)
            root._release(notif.id);
    }

    Timer {
        id: updateTimer
        interval: 30
        onTriggered: root._flushUpdates()
    }

    // Makes `notif` the current popup, records it in the history (moving it to the top)
    // and, unless do-not-disturb is on, plays the sound and emits `shown`.
    function _present(notif, actions, live): void {
        root.currentId = notif.id;
        root.currentActions = actions;
        root.currentLive = live;
        root.appName = notif.appName || "";
        root.appIcon = notif.appIcon || "";
        root.image = notif.image || "";
        root.title = notif.summary || root.appName;
        root.body = notif.body || "";

        root._record({
            nid: notif.id,
            appName: root.appName,
            appIcon: root.appIcon,
            image: root.image,
            title: root.title,
            body: root.body,
            time: Math.floor(Date.now() / 1000),
            actionsJson: JSON.stringify(actions),
            live: live,
            critical: notif.urgency === NotificationUrgency.Critical
        });

        if (!root.doNotDisturb) {
            root.playNotificationSound();
            root.shown();
        }
    }

    // Entry point for every notification received over D-Bus.
    function _onNotification(notif): void {
        const actions = root._actionList(notif);
        // Without actions there is nothing to invoke later, so close it right away
        // like before; with actions the object has to stay alive.
        const retain = actions.length > 0;

        // Read everything first: dismissing destroys the object.
        root._present(notif, actions, retain);

        if (retain) {
            notif.tracked = true;
            if (root._live[notif.id] !== notif) {
                root._live[notif.id] = notif;
                root._watch(notif);
            }
        } else {
            notif.dismiss();
        }
    }

    ListModel {
        id: historyModel
    }

    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        actionsSupported: true

        onNotification: (notif) => root._onNotification(notif)
    }

    Process {
        id: soundProc
    }
}
