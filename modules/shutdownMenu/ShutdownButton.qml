import QtQuick
import QtQuick.Controls
import Quickshell
import qs.components
import qs.services

Button {
    focus: true
    iconSource: Quickshell.iconPath("system-shutdown")
    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            "parent": () => {
                setVisibility(false);
            },
            "right": () => {
                reboot.focus = true;
            }
        });
    }
    onClick: System.shutDown
}
