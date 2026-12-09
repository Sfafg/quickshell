import QtCore
import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    property alias usage: adapter.usageList

    FileView {
        id: fileView

        path: StandardPaths.writableLocation(StandardPaths.AppDataLocation) + "/app_usage.txt"
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: adapter

            property var usageList: ({
            })
        }

    }

}
