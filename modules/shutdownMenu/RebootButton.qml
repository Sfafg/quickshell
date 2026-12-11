import QtQuick
import QtQuick.Controls
import Quickshell
import qs.components
import qs.config
import qs.services

Button {
    color: panel.buttonColor
    buttonSize: panel.buttonSize
    iconSize: panel.iconSize
    iconSource: Quickshell.iconPath("system-reboot")
    iconColor: panel.iconColor
    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            "parent": () => {
                setVisibility(false);
            },
            "left": () => {
                shutdown.focus = true;
            },
            "right": () => {
                logout.focus = true;
            }
        });
    }
    onClick: System.reboot
}
