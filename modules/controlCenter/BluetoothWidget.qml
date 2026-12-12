import Quickshell
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Widgets
import Qt5Compat.GraphicalEffects
import qs.config
import qs.components
import qs.services
import qs.utils

ColumnLayout{
property alias widgetFocus: widget.focus
property alias moreActive: view.visible
property alias onMore: widget.onMore
property alias more: view
Widget{
    id:widget
    iconSource: Quickshell.iconPath("network-bluetooth")
    isActive: Bluetooth.defaultAdapter?.enabled ?? false
    mainText: "Bluetooth"
    secondaryText: isActive ? "on" : "off"
    onMore: isActive? function(){view.visible=!view.visible} : null
    onClick:function(){
        isActive = !isActive
        Bluetooth.defaultAdapter.enabled = isActive
        Bluetooth.defaultAdapter.pairable = true;
    }

    onIconClick:function(){
        Bluetooth.defaultAdapter.discovering = true;
        Bluetooth.defaultAdapter.pairable = true;
        Bluetooth.defaultAdapter.discoverable = true;
    }
    busy:Bluetooth.defaultAdapter.discoverable

    Keys.onPressed: (event) => {
        Navigation.handleKeys(event, {
            down: () => { if (!view.visible) return false; view.focus = true; },
            child: () => { view.visible = !view.visible; }
        });
    }

}

ItemList{
    id: view

    visible: false
    model: ScriptModel {
        values: [...Bluetooth.devices.values]
        .filter(d=> d.deviceName.length > 0)
        .sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name))
    }

    maxShownItemCount: 6
    itemHeight: 40
    navigationParent: widget

    delegate:
    ListItem{
        RowLayout{
            anchors.verticalCenter:parent.verticalCenter
            spacing: 5
            Item{}
            BusyIndicator{
                id: busy
                visible: modelData.state == BluetoothDeviceState.Disconnecting || modelData.state == BluetoothDeviceState.Connecting || modelData.pairing
                running:true
                layer.enabled: true
                layer.effect: ColorOverlay { color: "white" }
            }
            IconImage {
                visible: !busy.visible
                source: Quickshell.iconPath(modelData.icon || "computer")
                implicitSize: 30
            }
            Text{
                font.pixelSize: Fnt.fontSize2
                font.family: Fnt.fontFamily
                text: Utils.limitStr(modelData.deviceName || modelData.address, 18) 
                color: modelData.paired ? (modelData.connected ? Theme.text : Theme.text1) : Theme.textSecondary
            }
        }

        onSelected: (button)=>{
            if (button === Qt.RightButton)
            {
                modelData.forget();
                return
            }

            if(modelData.pairing) modelData.cancelPair()
            else if(modelData.paired)
                modelData.connected ? modelData.disconnect() : modelData.connect()
            else
                modelData.pair()
        }

    }
}
}
