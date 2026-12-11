import "../config"
import Qt5Compat.GraphicalEffects
import QtQuick
import Quickshell.Widgets

Item {
    id: root

    property alias iconSource: icon.source
    property real value: 0.5
    property var onMoved: null
    property var fillColor: Theme.accent

    implicitWidth: 100
    implicitHeight: 45
    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            left: () => {
                if (!onMoved)
                    return false;
                onMoved(Math.max(0, Math.min(1, value - 0.05)));
            },
            right: () => {
                if (!onMoved)
                    return false;
                onMoved(Math.max(0, Math.min(1, value + 0.05)));
            }
        });
    }

    ClippingRectangle {
        id: track

        anchors.fill: parent
        radius: height / 2
        color: Theme.primary3
        border.width: Theme.selectedBorderWidth
        border.color: parent.activeFocus ? Theme.selectedBorder : "transparent"

        Rectangle {
            id: fill

            width: track.width * value
            height: track.height - Theme.selectedBorderWidth * 2
            radius: height / 2
            color: root.fillColor
        }

    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onPositionChanged: (mouse) => {
            if (onMoved)
                onMoved(Math.max(0, Math.min(1, mouse.x / track.width)));

        }
        onPressed: (mouse) => {
            if (onMoved)
                onMoved(Math.max(0, Math.min(1, mouse.x / track.width)));

        }
    }

    Rectangle {
        anchors.fill: parent
        color: "transparent"
        anchors.margins: 8

        IconImage {
            id: icon

            implicitSize: 28
            anchors.verticalCenter: parent.verticalCenter
            layer.enabled: true

            layer.effect: ColorOverlay {
                color: Theme.primary2
            }

        }

    }

}
