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

    PanelWindow {
        id: statusBar

        property bool shouldBeVisible: false
        property bool beingHovered: false

        screen: Quickshell.screens.find((s) => {
            return s.active;
        })
        visible: false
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
                    Navigate.toggle(Context.controlCenter);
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
