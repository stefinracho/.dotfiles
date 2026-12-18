import QtQuick
import Quickshell

Item {
    id: root

    required property ShellScreen screen

    anchors.fill: parent
    implicitHeight: Math.max(workspaces.implicitHeight, title.implicitHeight, rightSide.implicitHeight)

    Workspaces {
        id: workspaces
        screen: root.screen
        anchors.left: parent.left
    }

    WindowTitle {
        id: title
        screen: root.screen
        anchors.horizontalCenter: parent.horizontalCenter
        maxTitleWidth: {
            const sideWidth = Math.max(workspaces.width, rightSide.width);
            const available = root.width - 2 * (sideWidth + Theme.space(2));
            return Math.max(0, Math.min(300, available));
        }
    }

    Row {
        id: rightSide

        anchors.right: parent.right
        spacing: Theme.space(2)

        TimeTracker {}
        Battery {}
        SystemTray {}
        DateTime {}
    }
}
