import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.config

ListView {
    id: view

    property int maxShownItemCount: 4
    property int itemHeight: 40
    property var navigationParent: null

    spacing: 10
    Layout.preferredHeight: (itemHeight + spacing) * Math.min(view.count, maxShownItemCount) + (view.count > maxShownItemCount ? spacing / 2 : -spacing)
    Layout.fillWidth: true
    clip: true
    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            "down": () => {
                positionViewAtIndex(currentIndex, ListView.Visible);
                if (currentIndex >= count - 1)
                    return false;

                currentIndex = currentIndex + 1;
            },
            "up": () => {
                positionViewAtIndex(currentIndex, ListView.Visible);
                if (currentIndex <= 0) {
                    navigationParent.focus = true;
                    return ;
                }
                currentIndex = currentIndex - 1;
            },
            "parent": () => {
                view.visible = false;
                navigationParent.focus = true;
            }
        });
    }
}
