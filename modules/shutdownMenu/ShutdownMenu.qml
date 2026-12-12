import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs
import qs.components
import qs.config
import qs.services

PopupWindow {
    id: shutdownMenu

    property alias focusGrab: grab.active

    onVisibleChanged: {
        if (!visible && !Context.statusBar.beingHovered)
            Context.statusBar.visible = Context.statusBar.shouldBeVisible;

    }
    color: "transparent"
    visible: false
    implicitWidth: 200
    implicitHeight: 60
    Component.onCompleted: Context.shutdownMenu = shutdownMenu

    HyprlandFocusGrab {
        id: grab

        windows: [shutdownMenu]
        active: false
        onActiveChanged: {
            if (!active)
                shutdownMenu.visible = false;

        }
    }

    Rectangle {
        id: panel

        property real buttonSize: 40
        property real iconSize: 30
        property color iconColor: Theme.accent
        property color buttonColor: Theme.primary2

        anchors.fill: parent
        radius: 10
        color: Theme.background

        RowLayout {
            anchors.centerIn: parent
            spacing: 30

            ShutdownButton {
                color: panel.buttonColor
                buttonSize: panel.buttonSize
                iconSize: panel.iconSize
                iconColor: panel.iconColor
            }

            RebootButton {
                color: panel.buttonColor
                buttonSize: panel.buttonSize
                iconSize: panel.iconSize
                iconColor: panel.iconColor
            }

            LogoutButton {
                color: panel.buttonColor
                buttonSize: panel.buttonSize
                iconSize: panel.iconSize
                iconColor: panel.iconColor
            }

        }

    }

    mask: Region {
        item: panel
    }

}
