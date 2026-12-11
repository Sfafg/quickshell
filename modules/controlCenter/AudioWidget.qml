import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell.Services.Pipewire
import qs.components
import qs.config
import qs.services
import qs.utils

ColumnLayout{
    property alias widgetFocus: widget.focus
    property alias moreActive: view.visible
    property alias onMore: widget.onMore
    property alias more: view

    Widget{
        id:widget
        iconSource: Quickshell.iconPath("audio-headphones")
        isActive: !Audio.defaultSink?.audio.muted ?? false
        mainText: "Audio"
        secondaryText: Utils.limitStr(Pipewire.defaultAudioSink?.description ?? "", 16) 
        onMore: function(){view.visible=!view.visible}
        onClick:function(){
            isActive = !isActive
            Audio.defaultSink.audio.muted = !isActive
        }

        Keys.onPressed: (event) => {
            Navigation.handleKeys(event,{
                "down":()=>{if(!view.visible) return false; view.focus=true; },
                "child":()=>{view.visible=!view.visible;} 
            });
        }
    }

    ItemList{
        id: view
        visible: false
        model: Pipewire.nodes.values
            .filter(n => n.audio && n.description.length > 0)
            .sort((a, b) => {
                if (a.isSink !== b.isSink)
                    return a.isSink ? -1 : 1

                if (a.isSink && b.isSink) {
                    const aDefault = Pipewire.defaultAudioSink === a
                    const bDefault = Pipewire.defaultAudioSink === b

                    if (aDefault !== bDefault)
                        return aDefault ? -1 : 1
                }

                return 0
            })
        maxShownItemCount: 6
        itemHeight: 40
        navigationParent:widget

        delegate:
        ListItem{
            RowLayout{
                anchors.verticalCenter:parent.verticalCenter
                spacing: 5
                Item{} 
                IconImage {
                    source: Quickshell.iconPath(modelData.isSink ? "audio-headphones" : "audio-input-microphone")
                    implicitSize: 30
                }
                Text{
                    font.family: Fnt.fontFamily
                    font.pixelSize: Fnt.fontSize2
                    text: Utils.limitStr(modelData.description, 24)
                    color: modelData.isSink ?
                            Pipewire.defaultAudioSink == modelData ? Theme.text : Theme.text1:
                            Pipewire.defaultAudioSource == modelData ? Theme.text : Theme.text1
                }
            }

            onSelected:(button)=>{
                modelData.isSink
                    ? Pipewire.preferredDefaultAudioSink = modelData
                    : Pipewire.preferredDefaultAudioSource = modelData;
            }
        }
    }
}
