pragma Singleton
import Quickshell
import QtQuick

// The notification currently on offer. Call `show()` to post one; views bind to
// `title`/`body` and anything that needs to react (timers, animations) listens
// for `shown`.
Singleton {
    id: root

    property string title: ""
    property string body: ""

    signal shown()

    function show(title: string, body: string): void {
        root.title = title;
        root.body = body;
        shown();
    }
}
