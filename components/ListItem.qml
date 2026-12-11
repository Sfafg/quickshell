import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.config

Rectangle {
    id: rect

    property var onSelected: null

    focus: true
    color: Theme.primary3
    width: ListView.view.width
    height: ListView.view.itemHeight
    radius: 15
    border.width: activeFocus ? Theme.selectedBorderWidth : 0
    border.color: Theme.selectedBorder
    Keys.onPressed: (event) => {
        if (onSelected == null)
            return ;

        Navigation.handleKeys(event, {
            "select": () => {
                return onSelected(Qt.LeftButton);
            }
        });
    }

    MouseArea {
        id: mouseArea

        enabled: onSelected
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function(mouse) {
            onSelected(mouse.button);
        }
    }

}
