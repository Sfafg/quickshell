import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

ClippingRectangle {
    id: root

    property real minX: Math.min.apply(null, MonitorsConfig.monitors.map((m) => {
        return m.x;
    }))
    property real minY: Math.min.apply(null, MonitorsConfig.monitors.map((m) => {
        return m.y;
    }))
    property real maxX: Math.max.apply(null, MonitorsConfig.monitors.map((m) => {
        return m.x + m.displayWidth;
    }))
    property real maxY: Math.max.apply(null, MonitorsConfig.monitors.map((m) => {
        return m.y + m.displayHeight;
    }))
    property real scale: width / (maxX - minX) * 0.87

    Layout.fillWidth: true
    implicitHeight: width * (maxY - minY) / (maxX - minX)
    radius: 10
    color: Theme.primary4
    border.width: Theme.selectedBorderWidth
    border.color: activeFocus ? Theme.selectedBorder : "transparent"
    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            "child": () => {
                displays.itemAt(0).focus = true;
            }
        });
    }

    Repeater {
        id: displays

        model: MonitorsConfig.monitors

        DisplayItem {
            x: modelData.x * root.scale + (root.width - (maxX + minX) * root.scale) / 2
            y: modelData.y * root.scale + (root.height - (maxY + minY) * root.scale) / 2
            width: modelData.displayWidth * root.scale
            height: modelData.displayHeight * root.scale
            color: modelData.disabled ? Theme.primary3 : Theme.primary2_5
            border.width: Theme.selectedBorderWidth
            border.color: activeFocus ? Theme.selectedBorder : (modelData.disabled ? Theme.accent2 : Theme.accent)
        }

    }

}
