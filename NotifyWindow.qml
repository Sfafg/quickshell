import qs.services
import qs.modules.controlCenter
import QtQuick
import Quickshell
import Quickshell.Hyprland
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Wayland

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
        implicitHeight: volumeSlider.height+10
        implicitWidth: 300


        exclusiveZone: 0
        exclusionMode: ExclusionMode.Ignore

        anchors {
            top: true
        }

        Connections{
            function onVolumeChanged(){
                if(Context.controlCenter.visible || Context.shutdownMenu.visible) return;
                statusBar.visible = true
                hideTimer.running=true
            }

            target: Audio.defaultSink?.audio
        }


        Timer {
            id: hideTimer
            interval: 1000
            running: false
            repeat: false
            onTriggered: statusBar.visible = false
        }

        ColumnLayout{
            anchors.fill: parent
            VolumeSlider {
                id: volumeSlider
                implicitWidth: parent.width
            }
        }

    }

}
