import QtQuick
import Quickshell
import Quickshell.Hyprland

BarWidget {
    id: root

    required property ShellScreen screen
    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)
    readonly property HyprlandWorkspace workspace: monitor?.activeWorkspace
    readonly property string windowTitle: {
        const address = workspace?.lastIpcObject.lastwindow;
        if (!address || address === "0x0") {
            return "";
        }

        const window = workspace.toplevels.values.find(w => w.address === address);
        return window?.title ?? workspace.lastIpcObject.lastwindowtitle ?? "";
    }

    visible: windowTitle.length > 0

    property int maxTitleWidth
    width: Math.min(implicitWidth, maxTitleWidth)

    Text {
        text: root.windowTitle
        color: Theme.foreground
        elide: Text.ElideRight
        font.pixelSize: Theme.fontSize
        padding: Theme.space(2)
    }
}
