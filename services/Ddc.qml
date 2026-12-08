import QtQuick
import Quickshell
import Quickshell.Io
pragma Singleton

Singleton {
    id: root

    property var displays: []
    property var currentCommand: null
    property var queue: []
    property var pendingBrightness: ({
    })
    property var writing: ({
    })
    property bool handling: false

    function refresh() {
        enqueue({
            "kind": "detect"
        });
    }

    function refreshState() {
        if (handling || process.running || queue.length > 0)
            return ;

        for (const display of displays) {
            enqueue({
                "kind": "query",
                "number": display.number
            });
        }
    }

    function findDisplay(number) {
        for (const display of displays) {
            if (display.number === number)
                return display;

        }
        return null;
    }

    function setBrightness(number, value) {
        const display = findDisplay(number);
        if (!display)
            return ;

        display.brightness = Math.max(0, Math.min(1, value));
        pendingBrightness[number] = Math.round(display.brightness * display.maxBrightness);
        if (!writing[number])
            sendBrightness(number);

    }

    function togglePower(number) {
        const display = findDisplay(number);
        if (!display)
            return ;

        setPower(number, !display.powerOn);
    }

    function setPower(number, on) {
        const display = findDisplay(number);
        if (!display)
            return ;

        console.log("DBG setPower display=" + number + " on=" + on);
        display.powerOn = on;
        enqueue({
            "kind": "power",
            "number": number,
            "on": on
        });
    }

    function sendBrightness(number) {
        if (pendingBrightness[number] === undefined)
            return ;

        const value = pendingBrightness[number];
        delete pendingBrightness[number];
        writing[number] = true;
        enqueue({
            "kind": "brightness",
            "number": number,
            "value": value
        });
    }

    function enqueue(command) {
        queue.push(command);
        if (!handling)
            runNext();

    }

    function runNext() {
        if (handling || process.running || queue.length === 0)
            return ;

        currentCommand = queue.shift();
        const command = currentCommand;
        let args = [];
        if (command.kind === "detect")
            args = ["ddcutil", "detect", "--brief"];
        else if (command.kind === "query")
            args = ["ddcutil", "--display", String(command.number), "getvcp", "10", "d6"];
        else if (command.kind === "brightness")
            args = ["ddcutil", "--display", String(command.number), "setvcp", "10", String(command.value)];
        else if (command.kind === "power")
            args = ["ddcutil", "--display", String(command.number), "setvcp", "d6", command.on ? "1" : "5"];
        process.exec(args);
    }

    function handleOutput(command, text) {
        if (command.kind === "detect") {
            handleDetected(text);
        } else if (command.kind === "query") {
            handleQuery(command.number, text);
        } else if (command.kind === "brightness") {
            writing[command.number] = false;
            if (pendingBrightness[command.number] !== undefined)
                sendBrightness(command.number);

        }
    }

    function handleDetected(text) {
        const detected = parseDetected(text);
        const existing = {
        };
        for (const display of displays) {
            existing[display.output] = display;
        }
        const next = [];
        for (const info of detected) {
            let display = existing[info.output];
            if (!display) {
                display = displayComponent.createObject(root, {
                    "number": info.number,
                    "output": info.output,
                    "name": info.name,
                    "manufacturer": info.manufacturer,
                    "model": info.model,
                    "serial": info.serial
                });
            } else {
                display.number = info.number;
                display.name = info.name;
                display.manufacturer = info.manufacturer;
                display.model = info.model;
                display.serial = info.serial;
            }
            next.push(display);
            enqueue({
                "kind": "query",
                "number": info.number
            });
        }
        const removed = [];
        for (const display of displays) {
            if (next.indexOf(display) === -1)
                removed.push(display);

        }
        displays = next;
        for (const display of removed) {
            display.destroy();
        }
    }

    function parseDetected(text) {
        const result = [];
        let current = null;
        for (let line of text.split(/\r?\n/)) {
            line = line.trim();
            let match = line.match(/^Display (\d+)$/);
            if (match) {
                current = {
                    "number": Number(match[1]),
                    "output": "",
                    "name": "",
                    "manufacturer": "",
                    "model": "",
                    "serial": ""
                };
                result.push(current);
                continue;
            }
            if (!current)
                continue;

            match = line.match(/^DRM connector:\s+card\d+-(.+)$/);
            if (match)
                current.output = match[1];

            match = line.match(/^Monitor:\s+([^:]+):([^:]+):(.*)$/);
            if (match) {
                current.manufacturer = match[1];
                current.model = match[2];
                current.serial = match[3];
                current.name = current.model && current.output ? `${current.model} (${current.output})` : (current.model || current.output);
            }
        }
        for (const display of result) {
            if (!display.name)
                display.name = display.output;

        }
        return result;
    }

    function handleQuery(number, text) {
        const display = findDisplay(number);
        if (!display)
            return ;

        let match = text.match(/VCP code 0x10[^:]*:\s*current value\s*=\s*(\d+),\s*max value\s*=\s*(\d+)/i);
        if (match) {
            display.maxBrightness = Number(match[2]) || 100;
            display.brightness = display.maxBrightness > 0 ? Number(match[1]) / display.maxBrightness : 0;
        }
        match = text.match(/VCP code 0xd6[^\n]*/i);
        if (match) {
            if (/DPM:\s*On/i.test(match[0]))
                display.powerOn = true;
            else if (/DPM:\s*Off/i.test(match[0]) || /sl=0x0[2-5]/i.test(match[0]))
                display.powerOn = false;
        }
    }

    Component.onCompleted: refresh()

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: root.refreshState()
    }

    Component {
        id: displayComponent

        QtObject {
            property int number: 0
            property string output: ""
            property string name: ""
            property string manufacturer: ""
            property string model: ""
            property string serial: ""
            property real brightness: 0.5
            property int maxBrightness: 100
            property bool powerOn: true
        }

    }

    Process {
        id: process

        onExited: {
            root.handling = true;
            const command = root.currentCommand;
            root.currentCommand = null;
            if (command)
                root.handleOutput(command, output.text);

            root.handling = false;
            nextTimer.start();
        }

        stdout: StdioCollector {
            id: output
        }

    }

    Timer {
        id: nextTimer

        interval: 0
        repeat: false
        onTriggered: root.runNext()
    }

}
