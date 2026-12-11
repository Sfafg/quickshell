import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs
import qs.components
import qs.config
import qs.services
import qs.utils

Scope {
    PanelWindow {
        id: appRunner

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        focusable: true
        color: "transparent"
        visible: false
        exclusionMode: ExclusionMode.Ignore
        onVisibleChanged: {
            inputField.text = "";
            inputField.focus = true;
        }
        Component.onCompleted: Context.appLauncher = appRunner

        HyprlandFocusGrab {
            id: grab

            windows: [appRunner]
            active: true
        }

        anchors {
            top: true
            left: true
            right: true
            bottom: true
        }

        Shortcut {
            sequence: "Escape"
            onActivated: appRunner.visible = false
        }

        Shortcut {
            sequence: "Return"
            onActivated: {
                appList.itemAtIndex(0).activate();
            }
        }

        Rectangle {
            id: panel

            anchors.centerIn: parent
            width: 400
            height: 600
            radius: 10
            color: Theme.background

            ColumnLayout {
                anchors.fill: parent

                Item {
                    height: 20
                }

                AppInputField {
                    id: inputField

                    onTextChanged: {
                        appList.positionViewAtIndex(0, ListView.Center);
                    }
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "child": () => {
                                appList.focus = true;
                                appList.currentIndex = 0;
                            }
                        });
                    }
                }

                AppList {
                    id: appList
                }

                Item {
                    height: 20
                }

            }

        }

        mask: Region {
            item: panel
        }

    }

}
