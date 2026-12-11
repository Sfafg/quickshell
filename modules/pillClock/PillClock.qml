import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs
import qs.modules.controlCenter
import qs.modules.shutdownMenu
import qs.services

Scope {
    id: root

    readonly property var targetScreen: {
        const focused = Hyprland.focusedMonitor;
        if (!focused)
            return null;

        for (const screen of Quickshell.screens) {
            const monitor = Hyprland.monitorFor(screen);
            if (monitor && monitor.name === focused.name)
                return screen;

        }
        return null;
    }

    PanelWindow {
        id: statusBar

        property bool shouldBeVisible: false
        property bool beingHovered: false

        screen: root.targetScreen ?? (Quickshell.screens.length > 0 ? Quickshell.screens[0] : null)
        visible: false
        // Keep the bar on the overlay layer instead of switching layers when the
        // control center opens. Changing layers recreates the popup surface, which
        // clears the focus grab and instantly closes the popup.
        WlrLayershell.layer: WlrLayer.Overlay
        Component.onCompleted: Context.statusBar = statusBar
        color: "transparent"
        implicitHeight: clockWidget.height + 10
        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore

        ControlCenter {
            id: controlCenter

            anchor.window: statusBar
            anchor.rect.x: statusBar.width / 2 - controlCenter.width / 2
            anchor.rect.y: statusBar.height + 13
        }

        ShutdownMenu {
            id: shutdownMenu

            anchor.window: statusBar
            anchor.rect.x: statusBar.width / 2 - shutdownMenu.width / 2
            anchor.rect.y: statusBar.height + 13
        }

        anchors {
            top: true
            left: true
            right: true
        }

        ClockWidget {
            id: clockWidget

            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            timeText: Time.time
            dateText: Context.controlCenter.visible ? Time.date : ""

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!Context.controlCenter.visible)
                        Context.statusBar.visible = true;

                    Context.controlCenter.visible = !Context.controlCenter.visible;
                    Context.controlCenter.focusGrab = Context.controlCenter.visible;
                    if (Context.controlCenter.visible) {
                        Context.appRunner.setVisibility(false);
                        Context.shutdownMenu.setVisibility(false);
                    }
                    if (!Context.controlCenter.visible)
                        Context.statusBar.visible = Context.statusBar.shouldBeVisible;

                }
            }

            HoverHandler {
                id: hover

                onHoveredChanged: {
                    statusBar.beingHovered = hovered;
                }
            }

        }

        mask: Region {
            item: clockWidget
        }

    }

}
