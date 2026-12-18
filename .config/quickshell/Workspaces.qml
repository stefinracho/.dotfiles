import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Widgets

Row {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    spacing: Theme.space(2)

    Repeater {
        model: Hyprland.workspaces

        delegate: WrapperRectangle {
            id: workspaceButton
            required property HyprlandWorkspace modelData

            visible: root.monitor !== null && modelData.monitor === root.monitor

            color: modelData.active ? Theme.background : "transparent"
            border.color: mouseArea.containsMouse ? Theme.ring : modelData.active ? Theme.border : "transparent"
            border.width: 1
            radius: Theme.radius

            Text {
                text: workspaceButton.modelData.id

                color: Theme.foreground
                font.pixelSize: Theme.fontSize
                padding: Theme.space(2)

                MouseArea {
                    id: mouseArea

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: workspaceButton.modelData.activate()
                }
            }
        }
    }
}
