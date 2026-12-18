import QtQuick

BarWidget {
    visible: TimeTrackerService.active

    Text {
        text: "󰥔"
        color: Theme.foreground
        font.pixelSize: Theme.fontSize
        padding: Theme.space(2)
    }
}
