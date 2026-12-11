import qs.components
import qs.config
import qs.utils
import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Widgets

ListItem {
    anchors.horizontalCenter: parent?.horizontalCenter
    color: Theme.primary4
    width: 350
    radius: 10
    function activate(){
        Utils.run(modelData)
        appRunner.visible = false;
    }

    RowLayout {
        anchors.verticalCenter: parent.verticalCenter
        ClippingRectangle{
            radius:10
            width:icon.implicitSize
            height:icon.implicitSize
            Layout.margins: 20
            color:"transparent"
            IconImage {
                id:icon
                implicitSize: 55
                source: Quickshell.iconPath(modelData.icon)
            }

        }

        Text {
            Layout.alignment: Qt.AlignVCenter
            text: Utils.limitStr(modelData.name, 25)
            color: Theme.text
            font.family: Fnt.fontFamily
            font.pixelSize: Fnt.fontSize1
        }

    }
    onSelected: (button)=> activate()
}
