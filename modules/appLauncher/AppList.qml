import qs.components
import qs.config
import qs.utils
import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Widgets

ItemList {
    model: ScriptModel {
        values: [...DesktopEntries.applications.values]
        .filter(e=> !e.noDisplay)
        .sort((a, b) => Utils.score(b, inputField.text.toLowerCase()) - Utils.score(a,inputField.text.toLowerCase()))
    }
    navigationParent: inputField
    Layout.alignment: Qt.AlignHCenter
    Layout.fillHeight: true
    itemHeight: 75

    delegate: AppItem {
    }
}
