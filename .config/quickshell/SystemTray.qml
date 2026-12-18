import QtQuick
import Quickshell
import Quickshell.Services.SystemTray as Tray
import Quickshell.Widgets

BarWidget {
    Row {
        padding: Theme.space(2)
        spacing: Theme.space(2)

        Repeater {
            model: Tray.SystemTray.items

            delegate: MouseArea {
                id: trayItem

                required property Tray.SystemTrayItem modelData

                implicitWidth: Theme.iconSize
                implicitHeight: Theme.iconSize
                acceptedButtons: Qt.LeftButton | Qt.RightButton

                onClicked: event => {
                    const item = trayItem.modelData;

                    if (event.button === Qt.LeftButton && !item.onlyMenu)
                        item.activate();
                    else if (item.hasMenu)
                        menuAnchor.open();
                }

                IconImage {
                    anchors.fill: parent
                    source: trayItem.modelData.icon
                }

                QsMenuAnchor {
                    id: menuAnchor
                    menu: trayItem.modelData.menu
                    anchor.item: trayItem
                }
            }
        }
    }
}
