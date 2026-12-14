pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import QtQuick

Singleton {
    id: root

    property string title: ""
    property string body: ""
    property string appName: ""
    property string appIcon: ""
    property string image: ""
    property bool doNotDisturb: false
    property string soundPath: Quickshell.shellDir + "/assets/notification.wav"
    property int soundCooldownMs: 400

    property double _lastSoundTime: 0

    signal shown()

    function playNotificationSound(): void {
        if (root.doNotDisturb)
            return;

        const now = Date.now();
        if (now - root._lastSoundTime < root.soundCooldownMs)
            return;

        root._lastSoundTime = now;
        soundProc.exec(["pw-play", root.soundPath]);
    }

    function show(notifTitle: string, notifBody: string, playSound = true): void {
        root.title = notifTitle;
        root.body = notifBody;

        if (root.doNotDisturb)
          return;

        if (playSound)
            root.playNotificationSound();
        root.shown();
    }

    NotificationServer {
        id: server
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: true
        actionsSupported: false

        onNotification: (notif) => {
            root.appName = notif.appName || "";
            root.appIcon = notif.appIcon || "";
            root.image = notif.image || "";
            root.title = notif.summary || root.appName;
            root.body = notif.body || "";

            if (!root.doNotDisturb) {
              root.playNotificationSound();
              root.shown();
            }

            notif.dismiss();
        }
    }

    Process {
        id: soundProc
    }
}
