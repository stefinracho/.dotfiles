import QtQuick
import Quickshell

BarWidget {
    id: dateTime

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Text {
        text: Qt.formatDateTime(clock.date, "yyyy-MM-dd hh:mm")
        color: Theme.foreground
        font.pixelSize: Theme.fontSize
        padding: Theme.space(2)
    }
}
