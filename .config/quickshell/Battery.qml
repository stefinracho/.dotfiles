import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Widgets

BarWidget {
    readonly property UPowerDevice battery: UPower.displayDevice

    visible: battery.ready && battery.isPresent

    Row {
        padding: Theme.space(2)
        spacing: Theme.space(1)

        IconImage {
            source: Quickshell.iconPath(battery.iconName)
            anchors.verticalCenter: parent.verticalCenter
            implicitSize: Theme.iconSize * 0.75
        }

        Text {
            text: `${Math.round(battery.percentage * 100)}%`
            color: Theme.foreground
            font.pixelSize: Theme.fontSize
        }
    }
}
