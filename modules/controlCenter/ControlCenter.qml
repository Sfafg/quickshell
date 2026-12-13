import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs
import qs.config
import qs.services

PopupWindow {
    id: window

    property alias focusGrab: grab.active
    property var focusX: 0

    visible: false
    color: "transparent"
    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight
    Component.onCompleted: Context.controlCenter = window
    onVisibleChanged: {
        if (visible)
            Ddc.refresh();

        if (!visible && !Context.statusBar.beingHovered && !Context.shutdownMenu.visible)
            Context.statusBar.visible = Context.statusBar.shouldBeVisible;

    }

    HyprlandFocusGrab {
        id: grab

        windows: [window]
        active: false
        onActiveChanged: {
            if (!active)
                window.visible = false;

        }
    }

    Connections {
        function onVisibleChanged() {
            if (window.visible)
                return ;

            networkWidget.widgetFocus |= networkWidget.more.focus;
            audioWidget.widgetFocus |= audioWidget.more.focus;
            bluetoothWidget.widgetFocus |= bluetoothWidget.more.focus;
            displayWidget.widgetFocus |= displayWidget.more.focus;
            networkWidget.more.visible = false;
            audioWidget.more.visible = false;
            bluetoothWidget.more.visible = false;
            dispPosWidget.visible = false;
        }

        target: window
    }

    Rectangle {
        id: content

        anchors.centerIn: parent
        implicitWidth: layout.implicitWidth + 30
        implicitHeight: layout.implicitHeight + 30
        radius: 10
        color: Theme.background

        ColumnLayout {
            id: layout

            anchors.centerIn: parent
            spacing: 12

            WorkspaceWidget {
                implicitWidth: parent.width
            }

            RowLayout {
                spacing: parent.spacing

                NetworkWidget {
                    id: networkWidget

                    widgetFocus: true
                    Layout.alignment: Qt.AlignTop
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "right": () => {
                                audioWidget.widgetFocus = true;
                                focusX = 1;
                            },
                            "down": () => {
                                bluetoothWidget.widgetFocus = true;
                            },
                            "parent": () => {
                                if (networkWidget.moreActive) {
                                    networkWidget.onMore();
                                    return ;
                                }
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        });
                    }
                }

                AudioWidget {
                    id: audioWidget

                    Layout.alignment: Qt.AlignTop
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "left": () => {
                                networkWidget.widgetFocus = true;
                                focusX = 0;
                            },
                            "down": () => {
                                displayWidget.widgetFocus = true;
                            },
                            "parent": () => {
                                if (audioWidget.moreActive) {
                                    audioWidget.onMore();
                                    return ;
                                }
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        });
                    }
                }

            }

            RowLayout {
                spacing: parent.spacing

                BluetoothWidget {
                    id: bluetoothWidget

                    Layout.alignment: Qt.AlignTop
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "up": () => {
                                networkWidget.widgetFocus = true;
                                if (networkWidget.moreActive)
                                    networkWidget.more.focus = true;

                            },
                            "down": () => {
                                if (dispPosWidget.visible) {
                                    dispPosWidget.focus = true;
                                    return ;
                                }
                                searchWidget.focus = true;
                            },
                            "right": () => {
                                displayWidget.widgetFocus = true;
                                focusX = 1;
                            },
                            "parent": () => {
                                if (bluetoothWidget.moreActive) {
                                    bluetoothWidget.onMore();
                                    return ;
                                }
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        });
                    }
                }

                DisplayWidget {
                    id: displayWidget

                    Layout.alignment: Qt.AlignTop
                    onMore: function() {
                        dispPosWidget.visible = !dispPosWidget.visible;
                    }
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "up": () => {
                                audioWidget.widgetFocus = true;
                                if (audioWidget.moreActive)
                                    audioWidget.more.focus = true;

                            },
                            "left": () => {
                                focusX = 0;
                                bluetoothWidget.widgetFocus = true;
                                if (bluetoothWidget.moreActive)
                                    bluetoothWidget.more.focus = true;

                            },
                            "down": () => {
                                if (dispPosWidget.visible) {
                                    dispPosWidget.focus = true;
                                    return ;
                                }
                                shutdownWidget.focus = true;
                            },
                            "child": () => {
                                dispPosWidget.visible = !dispPosWidget.visible;
                            },
                            "parent": () => {
                                if (dispPosWidget.moreActive) {
                                    dispPosWidget.onMore();
                                    return ;
                                }
                                if (!dispPosWidget.visible) {
                                    window.focusGrab = false;
                                    window.visible = false;
                                }
                                dispPosWidget.visible = false;
                            }
                        });
                    }
                }

            }

            DisplayPositionWidget {
                id: dispPosWidget

                visible: false
                Keys.onPressed: (event) => {
                    Navigation.handleKeys(event, {
                        "up": () => {
                            if (focusX == 0) {
                                bluetoothWidget.widgetFocus = true;
                                if (bluetoothWidget.moreActive)
                                    bluetoothWidget.more.focus = true;

                            } else if (focusX == 1) {
                                displayWidget.widgetFocus = true;
                            }
                        },
                        "down": () => {
                            if (focusX == 0)
                                searchWidget.focus = true;

                            if (focusX == 1)
                                shutdownWidget.focus = true;

                        },
                        "parent": () => {
                            displayWidget.focus = true;
                        }
                    });
                }
            }

            RowLayout {
                spacing: parent.spacing
                Layout.alignment: Qt.AlignCenter

                SearchWidget {
                    id: searchWidget

                    Layout.alignment: Qt.AlignVCenter
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "down": () => {
                                volumeSlider.sliderFocus = true;
                            },
                            "up": () => {
                                if (dispPosWidget.visible) {
                                    dispPosWidget.focus = true;
                                    return ;
                                }
                                bluetoothWidget.widgetFocus = true;
                                if (bluetoothWidget.moreActive)
                                    bluetoothWidget.more.focus = true;

                            },
                            "right": () => {
                                shutdownWidget.focus = true;
                                focusX = 1;
                            },
                            "parent": () => {
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        });
                    }
                }

                ShutdownWidget {
                    id: shutdownWidget

                    Layout.alignment: Qt.AlignVCenter
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "up": () => {
                                displayWidget.widgetFocus = true;
                                if (dispPosWidget.visible)
                                    dispPosWidget.focus = true;

                            },
                            "down": () => {
                                volumeSlider.sliderFocus = true;
                            },
                            "left": () => {
                                searchWidget.focus = true;
                                focusX = 0;
                            },
                            "parent": () => {
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        });
                    }
                }

            }

            VolumeSlider {
                id: volumeSlider

                implicitWidth: parent.width
                Keys.onPressed: (event) => {
                    Navigation.handleKeys(event, {
                        "up": () => {
                            if (focusX == 0)
                                searchWidget.focus = true;

                            if (focusX == 1)
                                shutdownWidget.focus = true;

                        },
                        "down": () => {
                            if (brightnessSliders.count > 0)
                                brightnessSliders.itemAt(0).sliderFocus = true;

                        },
                        "parent": () => {
                            window.focusGrab = false;
                            window.visible = false;
                        }
                    });
                }
            }

            Repeater {
                id: brightnessSliders

                model: Ddc.displays

                BrightnessSlider {
                    required property int index
                    required property var modelData

                    display: modelData
                    implicitWidth: parent.width
                    Keys.onPressed: (event) => {
                        Navigation.handleKeys(event, {
                            "up": () => {
                                if (index > 0)
                                    brightnessSliders.itemAt(index - 1).sliderFocus = true;
                                else
                                    volumeSlider.sliderFocus = true;
                            },
                            "down": () => {
                                if (index < brightnessSliders.count - 1)
                                    brightnessSliders.itemAt(index + 1).sliderFocus = true;
                                else if (spotifyWidget.visible)
                                    spotifyWidget.focus = true;
                                else if (notificationsWidget.visible)
                                    notificationsWidget.notificationList.focus = true;
                                else
                                    return false;
                            },
                            "select": () => {
                                Ddc.togglePower(modelData.number);
                            },
                            "selectAlternative": () => {
                                Ddc.togglePower(modelData.number);
                            },
                            "parent": () => {
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        });
                    }
                }

            }

            SpotifyWidget {
                id: spotifyWidget

                implicitWidth: parent.width
                implicitHeight: 150
                Keys.onPressed: (event) => {
                    Navigation.handleKeys(event, {
                        "up": () => {
                            if (brightnessSliders.count > 0)
                                brightnessSliders.itemAt(brightnessSliders.count - 1).sliderFocus = true;

                        },
                        "down": () => {
                            if (!notificationsWidget.visible)
                                return false;

                            notificationsWidget.notificationList.focus = true;
                        },
                        "parent": () => {
                            window.focusGrab = false;
                            window.visible = false;
                        }
                    });
                }
            }

            Spacer {
            }

            NotificationsWidget {
                id: notificationsWidget

                Keys.onPressed: (event) => {
                    Navigation.handleKeys(event, {
                        "parent": () => {
                            if (spotifyWidget.visible) {
                                spotifyWidget.focus = true;
                            } else {
                                window.focusGrab = false;
                                window.visible = false;
                            }
                        },
                        "up": () => {
                            if (spotifyWidget.visible)
                                spotifyWidget.focus = true;
                            else if (brightnessSliders.count > 0)
                                brightnessSliders.itemAt(brightnessSliders.count - 1).sliderFocus = true;
                            else
                                return false;
                        }
                    });
                }
            }

        }

    }

}
