import QtQuick
import QtQuick.Controls
import Quickshell
import qs.components
import qs.services

Button {
    color: panel.buttonColor
    buttonSize: panel.buttonSize
    iconSize: panel.iconSize
    iconSource: Quickshell.iconPath("system-log-out-rtl")
    iconColor: panel.iconColor
    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            "parent": () => {
                setVisibility(false);
            },
            "left": () => {
                reboot.focus = true;
            }
        });
    }
    onClick: System.logOut
}
