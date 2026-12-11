import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services
import qs.utils

Widget {
    id: widget

    property alias widgetFocus: widget.focus

    iconSource: Quickshell.iconPath("preferences-desktop-display")
    isActive: false
    mainText: "Display"
    // secondaryText: Display.monitors[0].mode
    implicitWidth: 260
}
