import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.components
import qs.config
import qs.services

Widget {
    // Keys.onPressed: (event) => {
    //     switch (event.key) {
    //         case Navigation.select: widget.isActive = !widget.isActive; break
    //         default: return
    //     }
    //     event.accepted = true
    // }

    id: widget

    property alias widgetFocus: widget.focus

    iconSource: Quickshell.iconPath("notifications-disabled")
    isActive: false
    mainText: "Do not disturb"
    secondaryText: isActive ? "on" : "off"
    onClick: function() {
        isActive = !isActive;
    }
}
