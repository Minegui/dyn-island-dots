pragma Singleton
import Quickshell
import QtQuick

// Current time plus the (pt-BR) strings the shell displays.
Singleton {
    id: root

    readonly property var weekdays: ["dom", "seg", "ter", "qua", "qui", "sex", "sáb"]
    readonly property var months: ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]

    readonly property date now: systemClock.date
    readonly property string time: Qt.formatDateTime(now, "hh:mm")
    readonly property string dateLabel: weekdays[now.getDay()] + ", " + now.getDate() + " de " + months[now.getMonth()]

    SystemClock {
        id: systemClock
        precision: SystemClock.Minutes
    }
}
