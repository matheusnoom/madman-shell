pragma Singleton

import Quickshell

Singleton {
    readonly property var dias: ["DOM", "SEG", "TER", "QUA", "QUI", "SEX", "SÁB"]
    readonly property var meses: ["JAN", "FEV", "MAR", "ABR", "MAI", "JUN", "JUL", "AGO", "SET", "OUT", "NOV", "DEZ"]

    readonly property string time: clock.date ? Qt.formatDateTime(clock.date, "HH:mm") : ""
    readonly property string seconds: clock.date ? ":" + Qt.formatDateTime(clock.date, "ss") : ""
    readonly property string stamp: clock.date ? Qt.formatDateTime(clock.date, "HH:mm") : ""
    readonly property string date: {
        const d = clock.date;
        if (!d)
            return "";
        const day = d.getDate() < 10 ? "0" + d.getDate() : "" + d.getDate();
        return dias[d.getDay()] + " " + day + " " + meses[d.getMonth()];
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }
}
