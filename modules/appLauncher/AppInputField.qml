import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.config
import qs.utils

TextField {
    Layout.alignment: Qt.AlignHCenter
    Layout.preferredHeight: 50
    Layout.preferredWidth: 350
    placeholderText: "Search app"
    focus: true
    palette.placeholderText: Theme.textSecondary
    palette.text: Theme.text
    horizontalAlignment: TextInput.AlignHCenter
    font.family: Fnt.fontFamily
    font.pixelSize: Fnt.fontSize

    background: Rectangle {
        radius: 8
        color: Theme.primary4
        border.width: 1
        border.color: Theme.accent2
    }

}
