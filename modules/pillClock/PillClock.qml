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
            dateText: controlCenter.visible ? Time.date : ""

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (!controlCenter.visible)
                        Context.statusBar.visible = true;

                    controlCenter.visible = !controlCenter.visible;
                    controlCenter.focusGrab = controlCenter.visible;
                    if (controlCenter.visible) {
                        Context.appRunner.setVisibility(false);
                        Context.shutdownMenu.setVisibility(false);
                    }
                    if (!controlCenter.visible)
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

        IpcHandler {
            function toggle() {
                if (!controlCenter.visible)
                    Context.statusBar.visible = true;

                controlCenter.visible = !controlCenter.visible;
                controlCenter.focusGrab = controlCenter.visible;
                if (controlCenter.visible) {
                    Context.appRunner.setVisibility(false);
                    Context.shutdownMenu.setVisibility(false);
                }
                if (!controlCenter.visible)
                    Context.statusBar.visible = Context.statusBar.shouldBeVisible;

            }

            target: "controlCenter"
        }

        IpcHandler {
            function toggle() {
                statusBar.shouldBeVisible = !statusBar.shouldBeVisible;
                statusBar.visible = statusBar.shouldBeVisible;
            }

            target: "statusBar"
        }

        mask: Region {
            item: clockWidget
        }

    }

}
