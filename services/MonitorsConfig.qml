import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    property var availableMonitors: null
    property var monitors: null

    function writeConfig(monitorsConfig) {
        let configText = "";
        for (let monitor of monitorsConfig) {
            console.log(Object.entries(monitor));
            monitor.mode = monitor.width + "x" + monitor.height + "@" + monitor.refreshRate;
            monitor.position = monitor.x + "x" + monitor.y;
            delete monitor.displayWidth;
            delete monitor.displayHeight;
            delete monitor.refreshRate;
            delete monitor.width;
            delete monitor.height;
            delete monitor.x;
            delete monitor.y;
            let t = JSON.stringify(monitor);
            t = t.slice(0, t.length - 1) + "," + t.slice(t.length - 1);
            t = t.replace(/:/g, "=");
            t = t.replace(/([\{,])/g, "$1\n");
            t = t.replace(/^\s*\"([a-zA-Z]+)\"/gm, "\t$1"); //" highlighting fix
            t = "hl.monitor(" + t + ")\n";
            configText += t + "\n";
        }
        configFile.setText(configText);
    }

    FileView {
        id: configFile

        function loadAndParseConfig() {
            this.reload();
            let monitorsConfig = [];
            let configBlocks = configFile.text().match(/\{[\s\S]*?\}/g) ?? [];
            for (let block of configBlocks) {
                block = block.replace(/=/g, ":");
                block = block.replace(/^\s*([a-zA-Z]+)/gm, "\"$1\"");
                let lastIndexPeriod = block.lastIndexOf(",");
                block = block.substring(0, lastIndexPeriod) + " " + block.substring(lastIndexPeriod + 1);
                let m = JSON.parse(block);
                // Postporcess each monitor config.
                let position = m.position.match(/^(-?\d+)x(-?\d+)$/);
                m.x = Number(position[1]);
                m.y = Number(position[2]);
                let modeData = m.mode.match(/^(\d+)x(\d+)@([\d.]+)$/);
                m.width = Number(modeData[1]);
                m.height = Number(modeData[2]);
                m.refreshRate = Number(modeData[3]);
                if ([1, 3, 5, 7].includes(m.transform)) {
                    m.displayWidth = m.height;
                    m.displayHeight = m.width;
                } else {
                    m.displayWidth = m.width;
                    m.displayHeight = m.height;
                }
                monitorsConfig.push(m);
            }
            root.monitors = monitorsConfig;
        }

        path: Quickshell.env("HOME") + "/dev/dotfiles/hypr/monitors.lua"
        blockLoading: true
        watchChanges: true
        onFileChanged: configFile.loadAndParseConfig()
        Component.onCompleted: configFile.loadAndParseConfig()
    }

    Process {
        id: availableMonitorsProcess

        command: ["hyprctl", "-j", "monitors"]
        running: true

        stdout: StdioCollector {
            onStreamFinished: {
                const monitors = JSON.parse(text);
                let dict = {
                };
                for (let monitor of monitors) {
                    dict[monitor.name] = monitor;
                }
                root.availableMonitors = dict;
            }
        }

    }

    Timer {
        id: timer

        interval: 5000
        running: true
        repeat: true
        onTriggered: {
            availableMonitorsProcess.running = true;
        }
    }

}
