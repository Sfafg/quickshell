import Qt5Compat.GraphicalEffects
import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.services

Item {
    id: root

    property var display: null
    property alias sliderFocus: slider.focus

    implicitWidth: 100
    implicitHeight: 45

    Slider {
        id: slider

        fillColor: root.display && root.display.powerOn ? Theme.accent : Theme.accent2
        anchors.fill: parent
        iconSource: display && display.brightness < 0.2 ? Quickshell.iconPath("brightness-low") : Quickshell.iconPath("brightness-high")
        value: display ? display.brightness : 0
        onMoved: (v) => {
            if (display)
                Ddc.setBrightness(display.number, v);

        }
    }

    Text {
        anchors.centerIn: parent
        text: display && Ddc.displays.length > 1 ? display.name : ""
        opacity: 0.35
        color: Theme.text
        font.pixelSize: Fnt.fontSize3
        font.family: Fnt.fontFamily
    }

    Item {
        id: powerButton

        width: parent.height - 10
        height: width
        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: 5

        IconImage {
            id: powerIcon

            anchors.centerIn: parent
            implicitSize: 18
            source: Quickshell.iconPath("system-shutdown")
            layer.enabled: true

            layer.effect: ColorOverlay {
                color: root.display && root.display.powerOn ? Theme.accent : Theme.text1
            }

        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.display)
                    Ddc.togglePower(root.display.number);

            }
        }

    }

}
