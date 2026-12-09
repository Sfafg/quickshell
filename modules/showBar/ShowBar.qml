import "./services"
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs

Scope {
    Variants {
        model: Quickshell.screens

        delegate: PanelWindow {
            required property var modelData

            screen: modelData
            color: "transparent"
            implicitHeight: 60
            exclusiveZone: 0
            exclusionMode: ExclusionMode.Ignore

            anchors {
                top: true
                left: true
                right: true
            }

            Rectangle {
                id: region

                height: 4
                width: 120
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                color: "transparent"

                HoverHandler {
                    id: hover

                    onHoveredChanged: {
                        if (hovered) {
                            Context.statusBar.visible = true;
                            timer.running = false;
                        } else {
                            timer.running = true;
                        }
                    }
                }

            }

            mask: Region {
                item: region
            }

        }

    }

    Timer {
        id: timer

        interval: 500
        running: false
        repeat: false
        onTriggered: {
            if (Context.shutdownMenu.visible || Context.controlCenter.visible || Context.statusBar.beingHovered) {
                restart();
                return ;
            }
            Context.statusBar.visible = Context.statusBar.shouldBeVisible;
        }
    }

}
